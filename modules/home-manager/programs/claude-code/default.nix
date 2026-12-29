{ config, pkgs, ... }:
{
  home.packages = [ pkgs.nodejs ];

  programs.claude-code = {
    enable = true;

    mutableSettings = true;

    enableMcpIntegration = true;

    settings = {
      model = "opus";
      theme = "dark-ansi";
      statusLine = {
        type = "command";
        # runs from the checkout, not the nix store, so edits are live
        command = "${pkgs.nodejs}/bin/node ${config.home.homeDirectory}/nix-config/modules/home-manager/programs/claude-code/statusline.mjs";
        padding = 0;
      };
      extraKnownMarketplaces = {
        caveman.source = {
          source = "github";
          repo = "JuliusBrussee/caveman";
        };
        ponytail.source = {
          source = "github";
          repo = "DietrichGebert/ponytail";
        };
      };
      enabledPlugins = {
        "caveman@caveman" = true;
        "ponytail@ponytail" = true;
        "mattpocock-skills@claude-plugins-official" = true;
      };
    };
  };
}
