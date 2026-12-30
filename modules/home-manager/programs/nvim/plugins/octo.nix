let
  map = key: action: desc: {
    mode = "n";
    inherit key action;
    options.desc = desc;
  };
in
{
  programs.nixvim = {
    plugins.octo = {
      enable = true;
      settings = {
        picker = "fzf-lua";
        # bare Octo command opens picker of commands
        enable_builtin = true;
      };
    };

    keymaps = [
      (map "<leader>oi" "<cmd>Octo issue list<cr>" "List GitHub Issues")
      (map "<leader>op" "<cmd>Octo pr list<cr>" "List GitHub PullRequests")
      (map "<leader>od" "<cmd>Octo discussion list<cr>" "List GitHub Discussions")
      (map "<leader>on" "<cmd>Octo notification list<cr>" "List GitHub Notifications")
      {
        mode = "n";
        key = "<leader>os";
        action.__raw = ''
          function()
            local lazy, lz = pcall(require, "lz.n")
            if lazy then lz.trigger_load("octo.nvim") end
            require("octo.utils").create_base_search_command { include_current_repo = true }
          end
        '';
        options.desc = "Search GitHub";
      }
    ];
  };
}
