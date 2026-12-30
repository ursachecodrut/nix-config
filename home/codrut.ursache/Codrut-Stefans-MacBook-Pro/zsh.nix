{
  config,
  hmModules,
  lib,
  ...
}:

{
  imports = [ "${hmModules}/programs/zsh/fast-init.nix" ];

  # each of these runs a process in every new shell; the ones we want are in fast-init.nix
  home.shell.enableZshIntegration = false;
  programs.direnv.enable = lib.mkForce false;

  home.sessionVariables = {
    DOCKER_HOST = "unix://$HOME/.colima/docker.sock";
    GH_STACK_BACKGROUND = "terminal"; # Catppuccin instead of the GitHub canvas
    LD_PROJECT = "houston";
  };

  programs.zsh = {
    dotDir = config.home.homeDirectory;

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
    };

    shellAliases = {
      # sudo on this Mac does not search the Nix paths, so it needs the full path
      darwin-switch = "sudo /run/current-system/sw/bin/darwin-rebuild switch --flake ~/nix-config#Codrut-Stefans-MacBook-Pro";
      claude-work = "CLAUDE_CONFIG_DIR=\"$HOME/.claude-work\" claude";
      # expected by devops/scripts/local-alias-setup.sh, which cannot write to ~/.zshrc
      ra = "reauth";
      initstg = "./init.sh staging";
    };

    envExtra = ''
      [[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
    '';

    # `brew shellenv` without running brew. Nix stays ahead of Homebrew.
    profileExtra = ''
      export HOMEBREW_PREFIX=/opt/homebrew
      export HOMEBREW_CELLAR=/opt/homebrew/Cellar
      export HOMEBREW_REPOSITORY=/opt/homebrew
      export INFOPATH="/opt/homebrew/share/info:''${INFOPATH:-}"
      typeset -U path fpath
      path=(
        "$HOME/.local/bin"
        ''${(M)path:#*(/.nix-profile|/nix/|/etc/profiles/|/run/current-system)*}
        /opt/homebrew/bin
        /opt/homebrew/sbin
        $path
        "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
      )
      fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
      export PATH FPATH
    '';

    initContent = lib.mkMerge [
      # secrets and machine-local settings, not managed by Nix
      (lib.mkOrder 500 ''
        [[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
        ulimit -n 8192
      '')
      (lib.mkOrder 1000 ''
        export GPG_TTY=$TTY
        # follow the terminal's light/dark palette
        export FZF_DEFAULT_OPTS="--color=16"

        # Run a command with GITHUB_TOKEN from gh, e.g. `ghtok mise install`
        ghtok() { GITHUB_TOKEN=$(gh auth token) "$@"; }

        wtcd() {
          local line
          line=$(git worktree list \
              | fzf --height=~40% --layout=reverse --border=rounded \
                    --info=inline --prompt='worktree> ') || return
          cd "''${line%% *}"
        }

        if (( $+commands[ldcli] )); then
          _cached_init ldcli completion zsh
          source $REPLY
        fi
      '')
      # last, so mise's tools come first in PATH
      (lib.mkOrder 1400 (builtins.readFile "${hmModules}/programs/mise/activate.zsh"))
    ];
  };
}
