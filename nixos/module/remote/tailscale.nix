{
  lib,
  config,
  ...
}:
{
  options.remote.tailscale = {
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
  config = lib.mkIf config.remote.tailscale.enable {
    services.tailscale = {
      enable = true;
    }
    // lib.optionalAttrs (config.remote.tailscale.mode == "server") {
      useRoutingFeatures = "server";
    };
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
