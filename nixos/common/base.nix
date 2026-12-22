{ inputs, pkgs, ... }:
{
  imports = [
    ../module/moduleBundle.nix
    inputs.overleaf.nixosModules.default
  ];

  nixpkgs.config.allowUnfree = true;
  nix.registry.nixpkgs-unstable.flake = inputs.nixpkgs-unstable;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    download-buffer-size = 524288000;
    substituters = [ "https://aseipp-nix-cache.global.ssl.fastly.net" ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
  };

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  services.flatpak.enable = false;

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  programs.nix-ld.enable = true;

  programs.bash = {
    enable = true;
    promptInit = "";
    interactiveShellInit = ''
      if [ -n "$SSH_CONNECTION" ]; then
        PS1='\[\033[38;5;208m\][SSH]\[\033[1;32m\][\u]\[\033[1;34m\][\W]\[\033[1;31m\]$(__git_ps1 "[%s]") \[\033[0m\]\[\033[1;33m\]$ \[\033[1;37m\]'
      else
        PS1='\[\033[1;33m\] \[\033[1;32m\][\u]\[\033[1;34m\][\W]\[\033[1;31m\]$(__git_ps1 "[%s]") \[\033[0m\]\[\033[1;33m\]$ \[\033[1;37m\]'
      fi
      source ${./utils/.git-prompt.sh}
    '';
  };

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    upower.enable = true;
    power-profiles-daemon.enable = true;
  };

  hardware.bluetooth.enable = true;

  networking.hostName = "nixos";
  networking = {
    networkmanager.enable = true;
    firewall = {
      allowedTCPPorts = [ 53317 ];
      allowedUDPPorts = [ 53317 ];
    };
  };

  time.timeZone = "America/Bogota";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_CO.UTF-8";
    LC_IDENTIFICATION = "es_CO.UTF-8";
    LC_MEASUREMENT = "es_CO.UTF-8";
    LC_MONETARY = "es_CO.UTF-8";
    LC_NAME = "es_CO.UTF-8";
    LC_NUMERIC = "es_CO.UTF-8";
    LC_PAPER = "es_CO.UTF-8";
    LC_TELEPHONE = "es_CO.UTF-8";
    LC_TIME = "es_CO.UTF-8";
  };

  console.keyMap = "us";

  security.rtkit.enable = true;

  users.users.sia = {
    subUidRanges = [
      {
        startUid = 100000;
        count = 65536;
      }
    ];
    subGidRanges = [
      {
        startGid = 100000;
        count = 65536;
      }
    ];
    isNormalUser = true;
    description = "SIA";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "kvm"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINV0GH/6RpxC2lbsSkKajhFAL6IuDEdY4IX5z7+Im/VO sia@laptop"
    ];
  };

  system.stateVersion = "26.11";
}
