{
  lib,
  ...
}:

{
  imports = [
    ../../app/appBundle.nix
    ../../console/consoleBundle.nix
    ../../development/developmentBundle.nix
    ../../system/systemBundle.nix
  ];

  console = {
    multiplexer = {
      herdr.enable = true;
    };

    shell = {
      bash.enable = true;
      tools.enable = lib.mkDefault true;
    };
  };

  home = {
    username = "sia";
    homeDirectory = "/home/sia";
    stateVersion = "26.11";
  };

  nixpkgs.config.allowUnfree = true;

  programs.home-manager.enable = true;

}
