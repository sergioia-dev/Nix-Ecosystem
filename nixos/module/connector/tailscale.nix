{
  lib,
  config,
  ...
}:
{
  options.connector.tailscale = {
    enable = lib.mkEnableOption "Tailscale";
    mode = lib.mkOption {
      type = lib.types.enum [
        "server"
        "client"
      ];
      default = "client";
      description = ''
        Whether this host runs Tailscale as a server or client.
        `server` sets services.tailscale.useRoutingFeatures = "server"
        (enables routing/exit features). `client` leaves routing features at
        the upstream default ("none"), so the host is a plain client.
      '';
    };
  };
  config = lib.mkIf config.connector.tailscale.enable {
    services.tailscale = {
      enable = true;
      # Tailscale SSH: lets tailnet devices (e.g. the Herdr phone app) SSH in
      # using tailnet identity instead of managing authorized_keys.
      extraSetFlags = [ "--ssh" ];
    }
    // lib.optionalAttrs (config.connector.tailscale.mode == "server") {
      useRoutingFeatures = "server";
    };
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
