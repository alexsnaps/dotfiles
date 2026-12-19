-- Compatibility aliases for APIs that Neovim 0.13 renamed.
--
-- nvim-dap and nvim-dap-view are up to date but still call the old names.
-- Each one below is a pure rename, so it is pointed straight at its
-- replacement: no deprecation warning now, and no breakage when Neovim drops
-- the old name (0.15).
--
-- Remove an entry once the plugin that needs it has caught up; to see what
-- still relies on this file, comment out `require('compat')` in init.lua, run
-- a debug session and then `:checkhealth vim.deprecated`.

-- nvim-dap, nvim-dap-view
vim.uri_from_fname = vim.uri.from_fname
vim.uri_from_bufnr = vim.uri.from_buf
vim.uri_to_bufnr = vim.uri.to_buf
vim.uri_to_fname = vim.uri.to_fname
