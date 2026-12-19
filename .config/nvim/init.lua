-- disable netrw (neo-tree is the file explorer); must be set before plugins load
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- old API names that some plugins still call, mapped to their replacements
require("compat")

-- options first, so plugins see them when they are set up
require("set")
require("opts")
require("config.lazy")

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', ']b', '<cmd>bn<CR>', { desc = "Next buffer" })
vim.keymap.set('n', '[b', '<cmd>bp<CR>', { desc = "Previous buffer" })

-- inlay hints in every buffer whose server supports them
vim.lsp.inlay_hint.enable(true)
