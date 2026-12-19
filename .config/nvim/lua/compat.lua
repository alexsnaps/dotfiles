-- Compatibility aliases for APIs that Neovim 0.13 renamed.
--
-- A few installed plugins are up to date but still call the old names
-- (bufferline.nvim, todo-comments.nvim, neorg, pathlib.nvim, neo-tree's trash
-- fallback, lspconfig's clangd command). Each old name below is a pure rename,
-- so it is pointed straight at its replacement: no deprecation warning now,
-- and no breakage when Neovim drops the old name (0.15).
--
-- Remove an entry once the plugin that needs it has caught up; to see what
-- still relies on this file, comment out the `require("compat")` line in
-- init.lua and run `:checkhealth vim.deprecated`.

-- bufferline.nvim
vim.F.if_nil = vim.nonnil

-- todo-comments.nvim
vim.treesitter.get_captures_at_pos = function(buf, row, col)
  return vim.treesitter.get_captures(buf, { row, col })
end

-- neorg, pathlib.nvim, neo-tree, nvim-lspconfig (clangd)
vim.uri_decode = vim.uri.decode
vim.uri_encode = vim.uri.encode
vim.uri_from_bufnr = vim.uri.from_buf
vim.uri_from_fname = vim.uri.from_fname
vim.uri_to_bufnr = vim.uri.to_buf
vim.uri_to_fname = vim.uri.to_fname
