{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.console.shell.bash.enable = lib.mkEnableOption "Enables Bash configurations";

  config = lib.mkIf config.console.shell.bash.enable {
    home = {
      packages = with pkgs; [
        bash-completion
      ];

      shellAliases = {
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";
      };
    };
    programs.bash = {
      enable = true;
      bashrcExtra = ''
        eval "$(zoxide init --cmd cd bash)"
        bind 'set show-all-if-ambiguous on'
        set -o vi
        eval "$(fzf --bash)"
        bind 'TAB:menu-complete'
        bind "set completion-ignore-case on"
        if [ -f "$HOME/Nix-Ecosystem/.env" ]; then
            source "$HOME/Nix-Ecosystem/.env"
        fi
      '';
      initExtra = ''
        if [ -f /etc/bashrc ]; then
          . /etc/bashrc
        fi
      '';
    };
  };
}
