-- Keys that belong to no plugin. Everything else lives next to the thing it
-- drives: config/picker.lua, config/lsp.lua, config/git.lua, config/github.lua.
local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', ']b', '<cmd>bn<CR>', { desc = 'Next buffer' })
map('n', '[b', '<cmd>bp<CR>', { desc = 'Previous buffer' })

-- Diagnostics navigation (works with or without a language server); the full
-- message opens in a float at the target.
local function diagnostic_jump(count)
  vim.diagnostic.jump({
    count = count,
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
      end
    end,
  })
end

map('n', ']x', function() diagnostic_jump(1) end, { desc = 'Next diagnostic' })
map('n', '[x', function() diagnostic_jump(-1) end, { desc = 'Previous diagnostic' })

-- Sessions: one per directory, saved on exit (persistence.nvim).
map('n', '<leader>ss', function() require('persistence').load() end, { desc = '[s]ession: restore for this directory' })
map('n', '<leader>sl', function() require('persistence').load({ last = true }) end, { desc = '[s]ession: restore [l]ast' })
map('n', '<leader>sd', function() require('persistence').stop() end, { desc = "[s]ession: [d]on't save on exit" })
