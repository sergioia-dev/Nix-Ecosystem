{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.tool.herdr-core.enable = lib.mkEnableOption "Enables Herdr Core";
  config = lib.mkIf config.tool.herdr-core.enable {
    environment.systemPackages = with pkgs; [ herdr-core ];
  };
}
