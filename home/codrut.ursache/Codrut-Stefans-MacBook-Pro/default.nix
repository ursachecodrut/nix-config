{
  config,
  hmModules,
  lib,
  pkgs,
  ...
}:
let
  # herdr looks plugins up by path, so give them one that survives updates
  houstonWorktree = "${config.xdg.dataHome}/herdr-plugins/houston-worktree";
in
{
  imports = [
    "${hmModules}/common"
    "${hmModules}/programs/kitty"
    "${hmModules}/programs/ghostty"
    "${hmModules}/programs/aerospace"
    "${hmModules}/programs/agents"
    "${hmModules}/programs/opencode"
    "${hmModules}/programs/pi-coding-agent"
    ./nvim.nix
    ./zsh.nix
  ];

  home.packages = with pkgs; [
    beancount
    cmake
    coreutils-prefixed # g-prefixed like Homebrew's, so macOS date, ls etc. stay the default
    cosign
    csvkit
    gettext
    gh
    gnupg
    gum
    htop
    imagemagick
    ncdu
    nmap
    pipes
    pipx
    powershell
    redis
    tree-sitter
    typst
    usage # for mise autocomplete
    wget
    wireguard-tools
  ];

  agents.profile = "work";

  programs = {
    home-manager.enable = true;

    # Installed by Homebrew or their own updater, which are ahead of nixpkgs. Only configured here.
    kitty.package = null;
    opencode.package = null;
    pi-coding-agent.package = null;

    opencode.cli.session.sidebar = "hide";
    opencode.themes = {
      catppuccin-latte = ./opencode-themes/catppuccin-latte.json;
      catppuccin-mocha = ./opencode-themes/catppuccin-mocha.json;
    };

    # Homebrew's mise, because houston and devops require a recent version
    mise = {
      enable = true;
      package = null;
      enableBashIntegration = false;
      enableFishIntegration = false;
      enableNushellIntegration = false;
      globalConfig.settings.activate_shims = false; # shims would hide the Nix tools
      globalConfig.tools = lib.genAttrs [
        "aqua:remoteoss/dexter"
        "biome"
        "colima"
        "docker-cli"
        "docker-compose"
        "duckdb"
        "elixir"
        "erlang"
        "lima"
        "node"
        "postgres"
      ] (_: "latest");
    };

    git = {
      ignores = [ "**/.claude/settings.local.json" ];
      signing = {
        format = "ssh";
        key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
        signByDefault = true;
      };
      settings = {
        user.name = lib.mkForce "Codrut-Stefan Ursache";
        gpg.ssh.allowedSignersFile = "${config.home.homeDirectory}/.ssh/allowed_signers";
        merge.conflictStyle = "zdiff3";
        credential.helper = "osxkeychain"; # Apple's git sets this by default, Nix's does not
      };
    };
    delta.options = lib.mkForce { navigate = true; };

    kitty.font = lib.mkForce {
      name = "JetBrains Mono";
      size = 14;
    };

    btop.settings = {
      vim_keys = lib.mkForce false;
      proc_sorting = "memory";
      update_ms = 1900;
    };

    starship.settings = {
      add_newline = lib.mkForce true;
      format = lib.mkForce "$kubernetes$conda$directory$git_branch$line_break$character";
    };

    tmux = {
      historyLimit = lib.mkForce 50000;
      plugins = with pkgs.tmuxPlugins; [
        resurrect
        continuum
      ];
      extraConfig = ''
        set -g terminal-overrides ",xterm-256color:RGB"
        set -g extended-keys on
        set -g extended-keys-format csi-u
        unbind -T copy-mode-vi MouseDragEnd1Pane
        bind J swap-pane -D
        bind K swap-pane -U
        bind H swap-window -t -1\; select-window -t -1
        bind L swap-window -t +1\; select-window -t +1
      '';
    };

    herdr.settings.keys = {
      new_worktree = lib.mkForce "";
      command = [
        {
          key = "prefix+shift+g";
          type = "popup";
          command = "~/.config/herdr/new-worktree.zsh";
          description = "new worktree (sibling of repo)";
          height = 5;
        }
      ];
    };
  };

  catppuccin.btop.enable = lib.mkForce false;

  xdg.configFile."herdr/new-worktree.zsh" = {
    source = ./herdr/new-worktree.zsh;
    executable = true;
  };

  home = {
    file = {
      ".ideavimrc".source = ./ideavimrc;
      "${lib.removePrefix config.home.homeDirectory houstonWorktree}".source = ./herdr/houston-worktree;
    };

    activation.herdrLinkHoustonWorktree = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      ${lib.getExe config.programs.herdr.package} plugin link ${houstonWorktree} >/dev/null 2>&1 || true
    '';

    stateVersion = "26.05";
  };
}
