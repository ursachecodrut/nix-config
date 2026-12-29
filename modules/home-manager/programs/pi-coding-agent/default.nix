{
  config,
  inputs,
  lib,
  ...
}:
{
  programs.pi-coding-agent = {
    enable = true;

    # pi writes its model choice and changelog state to settings.json
    mutableSettings = true;

    settings.packages = [
      "git:github.com/DietrichGebert/ponytail@${inputs.ponytail.rev}"
      "git:github.com/JuliusBrussee/caveman@${inputs.caveman.rev}"
      {
        source = "git:github.com/mattpocock/skills@${inputs.mattpocock-skills.rev}";
        skills = map (lib.removePrefix "./") (lib.importJSON "${inputs.mattpocock-skills}/.claude-plugin/plugin.json")
        .skills;
      }
    ];
  };

  # links into the checkout, not the nix store, so pi can edit its own extensions live
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix-config/modules/home-manager/programs/pi-coding-agent/extensions";
}
