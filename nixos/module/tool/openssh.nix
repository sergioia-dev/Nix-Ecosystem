{
  lib,
  config,
  ...
}:
{
  options.tool.openssh.enable = lib.mkEnableOption "Enables Open SSH";
  config = lib.mkIf config.tool.openssh.enable {
    services.openssh = {
      enable = true;
      ports = [ 22 ];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = [ "sia" ];
      };
    };
  };
}

