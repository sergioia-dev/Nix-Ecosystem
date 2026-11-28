# Battery charge-threshold control — desktop-agnostic NixOS module.
#
# Options (under `system.profile.battery.setBatteryLimit`):
#   enable        = true;        # root oneshot at boot + CLI (default: false)
#   autoApply     = true;        # apply at boot via multi-user.target (default: true)
#   threshold     = 60;          # 1-100 (default: 60)
#   batteryDevice = "BAT0";      # /sys/class/power_supply/<device>
#
# Usage:
#   sudo battery-limit 60                       # one-off manual set
#   sudo battery-limit                          # show current state
#   systemctl status battery-charge-threshold.service        # inspect boot service
#   journalctl -u battery-charge-threshold                   # see boot-time result
#   cat  /sys/class/power_supply/BAT0/charge_control_end_threshold
#
# Why this is not a single `echo > sysfs` (the "it keeps charging after boot"
# bug):
#
#   * `charge_control_end_threshold` is advertised as RW but on ASUS hardware
#     the *read* path returns the driver's own cached copy of the last value it
#     wrote, not the real EC state (drivers/platform/x86/asus-wmi.c,
#     charge_control_end_threshold_show -> returns `charge_end_threshold`).
#     A read-back therefore cannot prove the EC accepted our value — but it
#     *can* prove that somebody wrote after us.
#   * asus_wmi_battery_add() force-writes RSOC=100 and caches 100 every time the
#     ACPI battery hook is (re-)registered, i.e. when asus-wmi probes. It does
#     `device_create_file()` first and the RSOC=100 write immediately after, so
#     a boot service that waits for the attribute to appear can win the race to
#     create it and still lose the race to set it: the driver overwrites both
#     the EC value and the cache microseconds later. This is why the old
#     `echo > $FILE 2>/dev/null || true` version silently left the laptop
#     charging to 100% on some boots and had to be re-run by hand.
#   * The old service also masked every failure (`2>/dev/null || true`) and
#     marked itself `RemainAfterExit=yes`, so a failed write was invisible and
#     never retried.
#
# So the apply helper retries, checks the exit status of the write and verifies
# that the value it wrote is still the last-written value after a settle delay.
# It runs once at boot (the only moment the firmware resets the threshold) and on
# demand from the CLI; failures surface in the journal instead of being swallowed.
#
# Deliberately NOT re-applied on AC plug/unplug or on resume: the ACPI battery
# hook is registered once, at asus-wmi probe, so neither a power-source change nor
# a suspend resets the threshold. A `change` uevent from the UCSI USB-C power
# source fires irregularly even while docked (every few minutes in the journal), so
# such a trigger would keep rewriting the configured value on top of a manual
# `battery-limit 90`.
#
# One firmware behaviour no code can fix: once the EC has stopped a charge cycle at
# the old limit, raising the limit does not necessarily resume charging (ASUS:
# stop at the limit, resume ~2% below it). Unplugging and replugging the charger
# does. `battery-limit` warns when it sees that state.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArgs
    mkEnableOption
    mkIf
    mkOption
    types
    ;

  cfg = config.system.profile.battery.setBatteryLimit;

  sysfsThreshold = "/sys/class/power_supply/${cfg.batteryDevice}/charge_control_end_threshold";

  # Shared by the boot service, the udev/resume re-triggers and the CLI.
  #
  #   battery-charge-threshold-apply <device> <threshold> [timeout-seconds]
  #
  # Exits 0 only when the threshold was written and is still the driver's last
  # written value after a settle delay; exits 1 on persistent failure with the
  # last error on stderr.
  applyScript = pkgs.writeShellApplication {
    name = "battery-charge-threshold-apply";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
        echo "usage: battery-charge-threshold-apply <device> <threshold> [timeout-seconds]" >&2
        exit 2
      fi

      device="$1"
      threshold="$2"
      timeout="$3"

      if ! [[ "$threshold" =~ ^[0-9]+$ ]] || (( threshold < 1 || threshold > 100 )); then
        echo "error: threshold must be an integer between 1 and 100 (got '$threshold')" >&2
        exit 2
      fi

      file="/sys/class/power_supply/$device/charge_control_end_threshold"
      deadline=$(( SECONDS + timeout ))
      attempt=0
      last_error=""

      while :; do
        attempt=$(( attempt + 1 ))

        if [ ! -e "$file" ]; then
          last_error="$file does not exist yet"
        elif write_error="$( { printf '%s\n' "$threshold" >"$file"; } 2>&1 )"; then
          readback="$(cat "$file" 2>/dev/null || echo '?')"
          if [ "$readback" != "$threshold" ]; then
            # Write "succeeded" but the cached value is not ours: another writer
            # (e.g. asus_wmi_battery_add() forcing RSOC=100) landed on top.
            last_error="wrote $threshold% but the attribute reads '$readback' back"
          else
            # Settle, then make sure nothing overwrote us right afterwards.
            sleep 1
            readback="$(cat "$file" 2>/dev/null || echo '?')"
            if [ "$readback" = "$threshold" ]; then
              echo "battery charge threshold on $device set to $threshold% (attempt $attempt)"
              exit 0
            fi
            last_error="threshold was overwritten to '$readback' after the write"
          fi
        else
          last_error="write to $file failed: $write_error"
        fi

        if [ "$SECONDS" -ge "$deadline" ]; then
          echo "error: could not set battery charge threshold on $device to $threshold%" \
            "after $attempt attempt(s) in ''${timeout}s: $last_error" >&2
          exit 1
        fi

        sleep 1
      done
    '';
  };
in
{
  options.system.profile.battery.setBatteryLimit = {
    enable = mkEnableOption "battery charge threshold control (boot service + CLI tool)";

    threshold = mkOption {
      type = types.int;
      default = 60;
      description = ''
        Desired battery charge threshold (1-100), written to the battery's
        `charge_control_end_threshold` sysfs attribute.
      '';
    };

    batteryDevice = mkOption {
      type = types.str;
      default = "BAT0";
      description = "Battery device name under `/sys/class/power_supply/` (e.g. `BAT0`).";
    };

    autoApply = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to apply the threshold automatically at boot via a root systemd service.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.threshold >= 1 && cfg.threshold <= 100;
        message = "system.profile.battery.setBatteryLimit.threshold must be between 1 and 100";
      }
    ];

    # `sudo battery-limit`        -> show current state
    # `sudo battery-limit <pct>`  -> apply now, with verification + retries
    environment.systemPackages = [
      (pkgs.writeShellScriptBin "battery-limit" ''
        #!${pkgs.runtimeShell}
        set -eu

        if [ "$#" -eq 0 ]; then
          if [ ! -e "${sysfsThreshold}" ]; then
            echo "error: ${sysfsThreshold} not found (charge threshold unsupported on this hardware)" >&2
            exit 1
          fi
          echo "device:    ${cfg.batteryDevice}"
          # NOTE: on ASUS this is the driver's cached copy, not a fresh EC read.
          echo "threshold: $(cat "${sysfsThreshold}")%  (driver-reported)"
          echo "capacity:  $(cat /sys/class/power_supply/${cfg.batteryDevice}/capacity 2>/dev/null || echo '?')%"
          echo "status:    $(cat /sys/class/power_supply/${cfg.batteryDevice}/status 2>/dev/null || echo '?')"
          exit 0
        fi

        if ${applyScript}/bin/battery-charge-threshold-apply ${escapeShellArgs [
          cfg.batteryDevice
        ]} "$1" 15; then
          battery=/sys/class/power_supply/${cfg.batteryDevice}
          capacity="$(cat "$battery/capacity" 2>/dev/null || echo 0)"
          status="$(cat "$battery/status" 2>/dev/null || true)"
          # Firmware latched the previous (lower) limit and stopped the charge
          # cycle: no software can restart it, a replug can. Not warned for the
          # normal "stopped just under the limit" hysteresis case.
          if [ "$status" = "Not charging" ] && (( capacity + 1 < $1 )); then
            echo "note: battery is at ''${capacity}% and not charging -- the firmware" >&2
            echo "      latched the old limit; unplug and replug the charger to resume." >&2
          fi
        else
          exit 1
        fi
      '')
    ];

    # Root oneshot that applies the threshold at boot, replacing the noctalia
    # battery-threshold plugin's user-space udev/rules + `battery_ctl` group
    # approach. Running as root means no per-user group membership is required
    # and no `udevadm trigger` / logout is needed after boot. Because this lives
    # in the shared profile module (imported via systemBundle), it works under
    # any desktop environment, not only Niri.
    systemd.services."battery-charge-threshold" = mkIf cfg.autoApply {
      description = "Set battery charge threshold to ${toString cfg.threshold}%";
      wantedBy = [ "multi-user.target" ];
      after = [ "sysinit.target" ];
      # The helper waits (up to 60s) for the sysfs attribute to appear, retries
      # on write failure and detects driver-side overwrites; Restart is only the
      # outer safety net for a battery that shows up very late.
      script = "exec ${applyScript}/bin/battery-charge-threshold-apply ${escapeShellArgs [
        cfg.batteryDevice
        (toString cfg.threshold)
        "60"
      ]}";
      # RemainAfterExit=no so `systemctl start` re-runs the helper on demand.
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = false;
        Restart = "on-failure";
        RestartSec = "30s";
      };
      # Do not rate-limit the retries away: a late battery is normal.
      unitConfig = {
        StartLimitIntervalSec = "1h";
        StartLimitBurst = 50;
      };
    };
  };
}
