{
  config,
  inputs,
  lib,
  ...
}:
let
  cavemanPlugin = "${inputs.caveman}/src/plugins/opencode";
  # unlike ponytail, caveman's plugin does not register its own skills and commands
  cavemanSkills = [
    "caveman"
    "ultracave"
    "megacave"
    "caveman-commit"
    "caveman-review"
    "caveman-compress"
    "caveman-stats"
    "caveman-help"
  ];
  mattpocockSkills = (lib.importJSON "${inputs.mattpocock-skills}/.claude-plugin/plugin.json").skills;
  # Claude Code syncs these from claude.ai into ~/.claude/skills, which opencode also reads
  claudeSkills = [
    "built-in-browser"
    "chrome-browser"
    "computer-use"
    "deep-research"
    "docs"
    "docx"
    "google-workspace"
    "import-memory"
    "message-grammar-check"
    "morning"
    "pdf"
    "pptx"
    "skill-creator"
    "slack-gif-creator"
    "software-architecture-design"
    "tandoor-recipe-json"
    "thesis-style-rewriter"
    "xlsx"
  ];
in
{
  programs.opencode = {
    enable = true;

    enableMcpIntegration = true;

    # ctrl+g opens the prompt in $EDITOR, like in pi and claude
    cli.keybinds."prompt.editor" = "ctrl+g,<leader>e";

    settings.plugins = [
      "${inputs.ponytail}/.opencode/plugins"
      cavemanPlugin
    ];

    settings.permissions = map (name: {
      action = "skill";
      resource = name;
      effect = "deny";
    }) claudeSkills;

    skills =
      lib.genAttrs cavemanSkills (name: "${inputs.caveman}/skills/${name}")
      // lib.listToAttrs (
        map (
          path:
          lib.nameValuePair (baseNameOf path) "${inputs.mattpocock-skills}/${lib.removePrefix "./" path}"
        ) mattpocockSkills
      );
    commands = lib.genAttrs cavemanSkills (
      name: builtins.readFile "${cavemanPlugin}/commands/${name}.md"
    );
  };

  # opencode replaces this link with its own copy when it saves settings, which would block the next switch
  xdg.configFile."opencode/cli.json".force = true;

  # links into the checkout, not the nix store, so opencode can edit its own plugins live
  xdg.configFile."opencode/plugins".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix-config/modules/home-manager/programs/opencode/plugins";

  catppuccin.opencode.enable = true;
}
