{ pkgs, ... }:

{
  imports = [
    ./colorscheme.nix
    ./treesitter.nix
    ./lualine.nix
    ./lsp.nix
    ./blink.nix
    ./fzf-lua.nix
    ./nvim-tree.nix
    ./gitsigns.nix
    ./marks.nix
    ./ts-autotag.nix
    ./snippets.nix
    ./trouble.nix
    ./conform.nix
    ./nvim-ufo.nix
    ./csvview.nix
    ./image.nix
    ./neogit.nix
    ./octo.nix
  ];

  programs.nixvim = {
    plugins = {
      colorizer.enable = true;
      indent-blankline.enable = true;
      nvim-surround.enable = true;
      render-markdown.enable = true;
      typst-preview.enable = true;
      tmux-navigator = {
        enable = true;
        settings.no_mappings = 1;
      };
    };

    extraConfigLua = ''
      dofile("${import ../../herdr/vim-herdr-navigation.nix { inherit pkgs; }}/editor/nvim.lua")
    ''
    + builtins.readFile ../autoroot.lua;
  };
}
