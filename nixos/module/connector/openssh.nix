{
  lib,
  config,
  ...
}:
{
  options.connector.openssh.enable = lib.mkEnableOption "Enables Open SSH";
  config = lib.mkIf config.connector.openssh.enable {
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
