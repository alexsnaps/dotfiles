-- Text objects, surroundings, pairs, key hints and the small editing helpers.

-- Better Around/Inside textobjects
--  - va)  - [V]isually select [A]round [)]paren
--  - yinq - [Y]ank [I]nside [N]ext [Q]uote
--  - ci'  - [C]hange [I]nside [']quote
--  - daf  - [D]elete [A]round [F]unction      (treesitter)
--  - vic  - [V]isually select [I]nside [C]lass/struct/impl
--  - ciF  - [C]hange [I]nside [F]unction call arguments
local ai = require('mini.ai')
ai.setup({
  n_lines = 500,
  custom_textobjects = {
    f = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),
    c = ai.gen_spec.treesitter({ a = '@class.outer', i = '@class.inner' }),
    F = ai.gen_spec.function_call(), -- mini.ai's default `f`, moved out of the way
  },
})

-- Add/delete/replace surroundings (brackets, quotes, etc.)
--  - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
--  - sd'   - [S]urround [D]elete [']quotes
--  - sr)'  - [S]urround [R]eplace [)] [']
require('mini.surround').setup()

-- Auto pairs. Brackets, " and ` close themselves; ' and > are only typed over,
-- never inserted (lifetimes, generics and apostrophes would fight it).
require('mini.pairs').setup({
  mappings = {
    ["'"] = { action = 'close', pair = "''", neigh_pattern = '[^\\].', register = { cr = false } },
    ['>'] = { action = 'close', pair = '<>', neigh_pattern = '[^\\].', register = { cr = false } },
  },
})
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('pairs-prose', { clear = true }),
  pattern = { 'text', 'mail' },
  callback = function(ev)
    vim.b[ev.buf].minipairs_disable = true
  end,
})

-- TODO/FIXME/HACK/NOTE in comments, and #rrggbb shown in its own colour.
local hipatterns = require('mini.hipatterns')
hipatterns.setup({
  highlighters = {
    fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
    hack = { pattern = '%f[%w]()HACK()%f[%W]', group = 'MiniHipatternsHack' },
    todo = { pattern = '%f[%w]()TODO()%f[%W]', group = 'MiniHipatternsTodo' },
    note = { pattern = '%f[%w]()NOTE()%f[%W]', group = 'MiniHipatternsNote' },
    hex_color = hipatterns.gen_highlighter.hex_color(),
  },
})

-- Key hints: press a prefix, wait, see what is behind it.
local miniclue = require('mini.clue')
miniclue.setup({
  triggers = {
    -- Leader triggers
    { mode = 'n', keys = '<Leader>' },
    { mode = 'x', keys = '<Leader>' },

    -- Built-in completion
    { mode = 'i', keys = '<C-x>' },

    -- `g` key
    { mode = 'n', keys = 'g' },
    { mode = 'x', keys = 'g' },

    -- Marks
    { mode = 'n', keys = "'" },
    { mode = 'n', keys = '`' },
    { mode = 'x', keys = "'" },
    { mode = 'x', keys = '`' },

    -- Registers
    { mode = 'n', keys = '"' },
    { mode = 'x', keys = '"' },
    { mode = 'i', keys = '<C-r>' },
    { mode = 'c', keys = '<C-r>' },

    -- Window commands
    { mode = 'n', keys = '<C-w>' },

    -- `z` key
    { mode = 'n', keys = 'z' },
    { mode = 'x', keys = 'z' },

    -- Dev
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
  },

  clues = {
    { mode = 'n', keys = '<Leader>b', desc = '+debug' },
    { mode = 'x', keys = '<Leader>b', desc = '+debug' },
    { mode = 'n', keys = '<Leader>c', desc = '+code' },
    { mode = 'n', keys = '<Leader>d', desc = '+document' },
    { mode = 'n', keys = '<Leader>f', desc = '+find' },
    { mode = 'n', keys = '<Leader>g', desc = '+git' },
    { mode = 'n', keys = '<Leader>h', desc = '+hunks' },
    { mode = 'x', keys = '<Leader>h', desc = '+hunks' },
    { mode = 'n', keys = '<Leader>o', desc = '+github' },
    { mode = 'n', keys = '<Leader>p', desc = '+paste' },
    { mode = 'n', keys = '<Leader>r', desc = '+refactor' },
    { mode = 'n', keys = '<Leader>s', desc = '+session' },
    { mode = 'n', keys = '<Leader>t', desc = '+test' },
    { mode = 'n', keys = '<Leader>x', desc = '+trouble' },
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },

  window = { delay = 300, config = { width = 'auto' } },
})

-- <C-a>/<C-x> that also understand dates, booleans, semver, ...
local function dial(direction, mode)
  return function()
    require('dial.map').manipulate(direction, mode)
  end
end

local map = vim.keymap.set
map('n', '<C-a>', dial('increment', 'normal'), { desc = 'Increment' })
map('n', '<C-x>', dial('decrement', 'normal'), { desc = 'Decrement' })
map('n', 'g<C-a>', dial('increment', 'gnormal'), { desc = 'Increment (additive)' })
map('n', 'g<C-x>', dial('decrement', 'gnormal'), { desc = 'Decrement (additive)' })
map('x', '<C-a>', dial('increment', 'visual'), { desc = 'Increment' })
map('x', '<C-x>', dial('decrement', 'visual'), { desc = 'Decrement' })
map('x', 'g<C-a>', dial('increment', 'gvisual'), { desc = 'Increment (additive)' })
map('x', 'g<C-x>', dial('decrement', 'gvisual'), { desc = 'Decrement (additive)' })

-- J splits or joins the syntax node under the cursor (arguments, tables, ...)
require('treesj').setup({ use_default_keymaps = false, max_join_length = 150 })
map('n', 'J', '<cmd>TSJToggle<cr>', { desc = 'Join Toggle' })

-- Indentation follows the file: a 4-space or tab-indented file is edited as
-- such, the 2 spaces from options.lua only apply to new and empty files.
require('guess-indent').setup({})

-- Rendered markdown in normal mode, raw text while editing a line.
require('render-markdown').setup({})

-- One session per directory, written on exit; restored on demand only
-- (<leader>ss, or `l` on the dashboard).
require('persistence').setup({})

-- :StartupTime
vim.g.startuptime_tries = 10
