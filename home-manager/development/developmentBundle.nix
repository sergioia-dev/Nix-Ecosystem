{ ... }:
{
  imports = [
    ./IDE/vscode/vscode.nix
    ./IDE/jetbrains/jetbrains.nix
    ./IDE/helix/helix.nix
    ./IDE/ADE/herdr-desktop.nix
    ./tool/penpot.nix
    ./tool/postman.nix
    ./tool/dbeaver.nix
    ./AI/opencode/opencode.nix
  ];
}
