-- :lcd to the nearest directory with a build.sh and use it for :make, so this
-- works per window, no matter where nvim was started.
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("codrut_autoroot", { clear = true }),
  callback = function(args)
    local file = vim.api.nvim_buf_get_name(args.buf)
    if vim.bo[args.buf].buftype ~= "" or file == "" then
      return
    end

    local build = vim.fs.find("build.sh", { upward = true, path = vim.fs.dirname(file) })[1]
    if not build then
      return
    end

    local root = vim.fs.dirname(build)
    if vim.fn.getcwd(0) ~= root then
      vim.cmd.lcd(root)
    end
    vim.bo[args.buf].makeprg = "./build.sh debug"
  end,
})
