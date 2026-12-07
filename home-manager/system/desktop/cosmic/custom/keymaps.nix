{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  terminalExe =
    if config.console.terminal.kitty.enable then
      "${lib.getExe pkgs.kitty}"
    else if config.development.IDE.ADE.herdr-desktop.enable then
      "${lib.getExe pkgs-unstable.herdr-desktop}"
    else if config.console.terminal.foot.enable then
      "${lib.getExe pkgs.foot}"
    else if config.console.terminal.cosmic.enable then
      "${lib.getExe pkgs.cosmic-term}"
    else
      throw "No terminal enabled in console.terminal";

  browserExe =
    if config.app.browser.brave.enable then
      "${lib.getExe pkgs.brave}"
    else if config.app.browser.firefox.enable then
      "${lib.getExe pkgs.firefox}"
    else if config.app.browser.chromium.enable then
      "${lib.getExe pkgs.chromium}"
    else
      throw "No browser enabled in app.browser";

in

{
  options.system.desktop.cosmic.custom.keymaps.enable =
    lib.mkEnableOption "Enable COSMIC shortcut customization";

  config =
    lib.mkIf (config.system.desktop.cosmic.enable && config.system.desktop.cosmic.custom.keymaps.enable)
      {
        wayland.desktopManager.cosmic.shortcuts = [
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                browserExe
              ];
              variant = "Spawn";
            };
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Open Web Browser";
            key = "Super+B";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                terminalExe
              ];
              variant = "Spawn";
            };
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Open The terminal";
            key = "Super+T";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "Close";
            key = "Super+X";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Left")
              ];
              variant = "MoveToOutput";
            };
            key = "Super+Alt+H";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Right")
              ];
              variant = "MoveToOutput";
            };
            key = "Super+Alt+L";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Up")
              ];
              variant = "MoveToOutput";
            };
            key = "Super+Alt+K";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Move window to upper monitor";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Down")
              ];
              variant = "MoveToOutput";
            };
            key = "Super+Alt+J";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Move window to lower monitor";
          }

          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Left")
              ];
              variant = "Move";
            };
            key = "Super+Ctrl+H";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Right")
              ];
              variant = "Move";
            };
            key = "Super+Ctrl+L";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Up")
              ];
              variant = "Move";
            };
            key = "Super+Ctrl+K";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Down")
              ];
              variant = "Move";
            };
            key = "Super+Ctrl+J";
          }

          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "PreviousWorkspace";
            key = "Ctrl+Alt+K";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "NextWorkspace";
            key = "Ctrl+Alt+J";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "MoveToPreviousWorkspace";
            key = "Ctrl+Alt+Shift+J";
          }

          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "MoveToNextWorkspace";
            key = "Ctrl+Alt+Shift+K";
          }
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "BrightnessDown")
              ];
              variant = "System";
            };
            key = "XF86MonBrightnessDown";
          }
          # Lock the screen (Fn+F7)
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "LockScreen")
              ];
              variant = "System";
            };
            key = "F7";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Lock the screen";
          }
          # Toggle touchpad (F8)
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "TouchpadToggle")
              ];
              variant = "System";
            };
            key = "F8";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Toggle touchpad";
          }
          # Disable default Super-only launcher binding
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" "Disable";
            key = "Super";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Disable default launcher";
          }

          # Open launcher with Super+A
          {
            action = config._module.args.cosmicLib.cosmic.mkRON "enum" {
              value = [
                (config._module.args.cosmicLib.cosmic.mkRON "enum" "Launcher")
              ];
              variant = "System";
            };
            key = "Super+A";
            description = config._module.args.cosmicLib.cosmic.mkRON "optional" "Open launcher";
          }
        ];
      };
}
