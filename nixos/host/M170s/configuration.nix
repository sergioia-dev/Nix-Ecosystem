{
  imports = [
    ../../common/base.nix
    ../../common/hardware/M170s.nix
  ];

  remote = {
    tailscale = {
      enable = true;
      mode = "client";
    };
    openssh.enable = true;
  };

  tool = {
    herdr-core.enable = true;
  };
}
