{ ... }:
{
  imports = [
    ../module/system/systemBundle.nix
    ../module/database/databaseBundle.nix
    ../module/tool/toolBundle.nix
    ../module/tool/tailscale.nix
  ];
}
