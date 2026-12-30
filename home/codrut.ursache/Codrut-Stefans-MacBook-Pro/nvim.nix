{ lib, ... }:

{
  programs.nixvim.performance.byteCompileLua = {
    enable = true;
    nvimRuntime = true;
    plugins = true;
  };

  # load command-only plugins on first use
  programs.nixvim.plugins = {
    lz-n.enable = true;
    octo.lazyLoad.settings.cmd = "Octo";
    neogit.lazyLoad.settings = {
      cmd = "Neogit";
      before.__raw = ''function() require("lz.n").trigger_load("diffview.nvim") end'';
    };
    diffview.lazyLoad.settings.cmd = [
      "DiffviewOpen"
      "DiffviewClose"
      "DiffviewFileHistory"
      "DiffviewLog"
    ];
    csvview.lazyLoad.settings.cmd = [
      "CsvViewEnable"
      "CsvViewToggle"
    ];
    trouble.lazyLoad.settings.cmd = "Trouble";
    typst-preview.lazyLoad.settings.ft = "typst";
  };

  programs.nixvim.plugins.lsp.servers = {
    # houston uses dexter, which mise installs
    elixirls.enable = lib.mkForce false;
    # not in the binary cache for macOS, so every update would build it with the .NET SDK
    marksman.enable = lib.mkForce false;
    dexter = {
      enable = true;
      package = null;
      extraOptions = {
        cmd = [
          "dexter"
          "lsp"
        ];
        filetypes = [
          "elixir"
          "eelixir"
          "heex"
        ];
        root_markers = [
          ".dexter/dexter.db"
          ".dexter.db"
          ".git"
          "mix.exs"
        ];
        init_options.followDelegates = true; # jump through defdelegate to the target function
      };
    };
  };
}
