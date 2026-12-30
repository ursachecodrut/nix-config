{
  programs.nixvim = {
    globals = {
      mapleader = " ";
    };
    keymaps = [
      # Remap space as leader key
      {
        mode = "";
        key = "<Space>";
        action = "<Nop>";
        options = { };
      }
      # zz centers your current view (handled in movement below)
      # Better vertical movement
      {
        mode = "n";
        key = "<C-d>";
        action = "<C-d>zz";
        options = { };
      }
      {
        mode = "n";
        key = "<C-u>";
        action = "<C-u>zz";
        options = { };
      }
      # General keymaps
      {
        mode = "i";
        key = "jk";
        action = "<ESC>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>nh";
        action = ":nohl<CR>";
        options = { };
      }
      # Increment and decrement numbers
      {
        mode = "n";
        key = "<leader>+";
        action = "<C-a>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>-";
        action = "<C-x>";
        options = { };
      }
      # Splitting
      {
        mode = "n";
        key = "<leader>sv";
        action = "<C-w>v";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>sh";
        action = "<C-w>s";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>se";
        action = "<C-w>=";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>sx";
        action = ":close<CR>";
        options = { };
      }
      # Tabbing
      {
        mode = "n";
        key = "<leader>to";
        action = ":tabnew<CR>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>tx";
        action = ":tabclose<CR>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>tn";
        action = ":tabn<CR>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>tp";
        action = ":tabp<CR>";
        options = { };
      }
      # Fast reload
      {
        mode = "n";
        key = "<leader>w";
        action = ":write<CR>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>q";
        action = ":quit<CR>";
        options = { };
      }
      {
        mode = "n";
        key = "<leader>bf";
        action.__raw = "vim.lsp.buf.format";
        options.desc = "Buffer format";
      }
      # Quickfix
      {
        mode = "n";
        key = "<leader>cq";
        action.__raw = "function() vim.fn.setqflist({}) print(\"Quickfix list cleared!\") end";
        options.desc = "Clear quickfix list";
      }
      {
        mode = "n";
        key = "<leader>qo";
        action = "<cmd>copen<CR>";
        options.silent = true;
      }
      {
        mode = "n";
        key = "<leader>qc";
        action = "<cmd>cclose<CR>";
        options.silent = true;
      }
      {
        mode = "n";
        key = "<leader>qn";
        action = "<cmd>cnext<CR>";
        options.silent = true;
      }
      {
        mode = "n";
        key = "<leader>qp";
        action = "<cmd>cprev<CR>";
        options.silent = true;
      }
      {
        mode = "x";
        key = "<leader>i";
        action = "c{gettext(\"<C-r><C-r>=escape(@\", '\"\\')<CR>\")}<Esc>";
        options = {
          silent = true;
          desc = "Wrap in gettext";
        };
      }
      {
        mode = "v";
        key = "<leader>ee";
        action = "c{<C-r>\"}<Esc>";
        options = {
          desc = "Wrap in {expression}";
        };
      }
      {
        mode = "v";
        key = "<leader>ea";
        action = "c{@<C-r>\"}<Esc>";
        options = {
          desc = "Wrap in {@attr}";
        };
      }
      {
        mode = "v";
        key = "<leader>ex";
        action = "c<%= <C-r>\" %><Esc>";
        options = {
          desc = "Wrap in <%= %>";
        };
      }
    ];
  };
}
