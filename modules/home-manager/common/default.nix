{
  userConfig,
  pkgs,
  ...
}:

{
  imports = [
    ../programs/git
    ../programs/zsh
    ../programs/starship
    ../programs/tmux
    ../programs/herdr
    ../programs/nvim
    ../programs/btop
    ../programs/direnv
    ../programs/yazi
    ../programs/nix-search-tv
    ../scripts
  ];

  catppuccin = {
    enable = true;
    autoEnable = false;
    flavor = "mocha";
    accent = "lavender";
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
      # lutris FHS env still pulls gtk2; nixpkgs marks it broken ahead of removal
      problems.handlers."gtk+".broken = "warn";
    };
  };

  home = {
    username = "${userConfig.name}";
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isDarwin then
        "/Users/${userConfig.name}"
      else
        "/home/${userConfig.name}";
  };

  home.packages =
    with pkgs;
    [
      tree
      jq
      fd
      dig
      dust
      unzip
      ripgrep
      rclone
      fastfetch
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
      tesseract
      unzip
    ];
}
