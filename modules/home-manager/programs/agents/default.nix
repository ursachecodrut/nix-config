{ config, lib, ... }:
let
  # links into the checkout, not the nix store, so agents can edit these files live
  here = "${config.home.homeDirectory}/nix-config/modules/home-manager/programs/agents";
  link = path: { source = config.lib.file.mkOutOfStoreSymlink "${here}/${path}"; };
in
{
  home.file = {
    ".agents/skills" = link "skills"; # read by both pi and opencode
    ".pi/agent/AGENTS.md" = link "AGENTS.md";
    ".pi/agent/mcp.json" = link "mcp.json";
    ".config/opencode/AGENTS.md" = link "AGENTS.md";
  };

  # same servers for opencode and claude, through their enableMcpIntegration
  programs.mcp = {
    enable = true;
    servers = (lib.importJSON ./mcp.json).mcpServers;
  };
}
