-- Neovim 0.13+, plugins through the built-in vim.pack.
-- Load order matters only at the top: options before plugins (so plugins see
-- them when they are set up), plugins before anything that configures them.
vim.g.start_time = vim.uv.hrtime() -- for the dashboard footer

vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

require('compat')
require('options')
require('pack')

require('config.ui')         -- theme, messages, dashboard, explorer, statusline
require('config.editing')    -- text objects, pairs, key hints, dial, treesj
require('config.treesitter')
require('config.completion')
require('config.lsp')
require('config.picker')     -- <leader>f*, <leader>g*
require('config.git')        -- hunks + blame
require('config.github')     -- <leader>o*
require('config.debug')      -- <leader>b*
require('config.test')       -- <leader>t*

require('keymaps')
require('autocmds')
