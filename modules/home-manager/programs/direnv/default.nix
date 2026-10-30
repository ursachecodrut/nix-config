{
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;

    nix-direnv.enable = true;

    # Silence status lines and the +VAR export diff; errors still show
    config.global = {
      hide_env_diff = true;
      log_format = "-";
    };
  };
}
