-- wrap/textwidth are managed by wrapping.nvim (soft vs hard mode per file).
-- Setting them here makes wrapping.nvim force hard mode.

-- Wrap soft-wrapped lines at word boundaries
vim.opt_local.linebreak = true

-- Preserve indentation on wrapped lines (keeps lists and blockquotes aligned)
vim.opt_local.breakindent = true
vim.opt_local.breakindentopt = "list:-1" -- Aligns wrapped lines cleanly under list bullets/numbers

-- Prevent automatic hard-wrapping while typing
vim.opt_local.formatoptions:remove("t")

-- Highlight only the current visual screen line rather than the whole paragraph
vim.opt_local.cursorlineopt = "screenline,number"

-- Navigate by visual screen lines unless a count (e.g., 5j) is given
local opts = { buffer = true, expr = true, silent = true }
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", opts)
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", opts)
vim.keymap.set({ "n", "x" }, "0", "g0", { buffer = true })
vim.keymap.set({ "n", "x" }, "$", "g$", { buffer = true })

