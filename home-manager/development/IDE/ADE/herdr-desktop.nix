{
  pkgs-unstable,
  lib,
  config,
  ...
}:
{
  options.development.IDE.ADE.herdr-desktop.enable = lib.mkEnableOption "Enables Herdr Desktop ADE";

  config = lib.mkIf config.development.IDE.ADE.herdr-desktop.enable {
    home.packages = with pkgs-unstable; [
      herdr-desktop
    ];
  };
}
