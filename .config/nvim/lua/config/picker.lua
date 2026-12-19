-- Fuzzy finding, on the snacks picker. LSP pickers are mapped per buffer in
-- config/lsp.lua, GitHub ones in config/github.lua.
local function pick(keys, source, desc)
  vim.keymap.set('n', keys, function()
    Snacks.picker[source]()
  end, { desc = desc })
end

pick('<leader>pp', 'registers', 'find registers')
pick('<leader>ff', 'files', 'find files')
pick('<leader>fe', 'recent', 'find old files')
pick('<leader>fb', 'buffers', 'find buffers')
pick('<leader>fj', 'jumps', 'find in jumplist')
pick('<leader>fC', 'commands', 'find commands')
pick('<leader>fg', 'grep', 'live grep')
pick('<leader>fh', 'help', 'find help tags')
pick('<leader>fk', 'keymaps', 'find keymap')
pick('<leader>fm', 'marks', 'find marks')
pick('<leader>gc', 'git_log_file', '[g]it buffer [c]ommits')
pick('<leader>gC', 'git_log', '[g]it [C]ommits')
pick('<leader>gs', 'git_status', '[g]it [s]tatus')
pick('<leader>gh', 'git_diff', '[g]it [h]unks')

-- The whole repository at once (review, commit, stash, conflicts): gitui in a
-- float. Quitting gitui closes the float.
vim.keymap.set('n', '<leader>gg', function()
  Snacks.terminal({ 'gitui' }, {
    cwd = Snacks.git.get_root(),
    win = { style = 'float', width = 0.9, height = 0.9, border = 'rounded' },
  })
end, { desc = '[g]it ui' })
