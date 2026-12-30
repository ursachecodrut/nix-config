{ config, lib, ... }:
let
  cfg = config.agents;
  # links into the checkout, not the nix store, so agents can edit these files live
  here = "${config.home.homeDirectory}/nix-config/modules/home-manager/programs/agents";
  link = path: { source = config.lib.file.mkOutOfStoreSymlink "${here}/${path}"; };
  linkSkills =
    dir:
    lib.mapAttrs' (name: _: lib.nameValuePair ".agents/skills/${name}" (link "${dir}/${name}")) (
      lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./${dir})
    );
in
{
  options.agents.profile = lib.mkOption {
    type = lib.types.enum [
      "personal"
      "work"
    ];
    default = "personal";
    description = ''
      Which MCP servers and skills this machine gets. `work` links skills one by
      one, so skills installed by other tools can stay in ~/.agents/skills.
    '';
  };

  config = {
    home.file = {
      ".pi/agent/AGENTS.md" = link "AGENTS.md";
      ".pi/agent/mcp.json" = link "mcp/${cfg.profile}.json";
      ".config/opencode/AGENTS.md" = link "AGENTS.md";
    }
    // (
      if cfg.profile == "work" then
        linkSkills "skills" // linkSkills "work-skills"
      else
        { ".agents/skills" = link "skills"; } # read by both pi and opencode
    );

    # same servers for opencode and claude, through their enableMcpIntegration
    programs.mcp = {
      enable = true;
      servers = (lib.importJSON ./mcp/${cfg.profile}.json).mcpServers;
    };
  };
}
