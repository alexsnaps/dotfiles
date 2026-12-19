-- Folding: syntax folds by default; buffers with a treesitter parser switch to
-- treesitter folds (see lua/plugins/treesitter.lua).
vim.opt.foldmethod = "syntax"
vim.opt.foldenable = false

vim.opt.colorcolumn = "+0"
vim.opt.textwidth = 120

vim.g.rust_recommended_style = 0
vim.g.have_nerd_font = true

-- :RustFeatures [feature...]  set the cargo features rust-analyzer checks with
vim.api.nvim_create_user_command('RustFeatures', function(opts)
  local client = vim.lsp.get_clients({ name = "rust-analyzer" })[1]
  if not client then
    vim.notify("RustFeatures: rust-analyzer is not running", vim.log.levels.WARN)
    return
  end
  local settings = client.config.settings or {}
  settings["rust-analyzer"] = settings["rust-analyzer"] or {}
  settings["rust-analyzer"].cargo = settings["rust-analyzer"].cargo or {}
  settings["rust-analyzer"].cargo.features = opts.fargs
  client.config.settings = settings
  client:notify("workspace/didChangeConfiguration", { settings = settings })
end, { nargs = '*' })
