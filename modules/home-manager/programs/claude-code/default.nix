{ pkgs, ... }:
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
        command = "${pkgs.nodejs}/bin/npx -y ccstatusline@latest";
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
