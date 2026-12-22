{ ... }:
{
  imports = [
    ./system/systemBundle.nix
    ./database/databaseBundle.nix
    ./tool/toolBundle.nix
    ./connector/connectorBundle.nix
  ];
}
