local group = vim.api.nvim_create_augroup('config', { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Flash what was just yanked or put.
autocmd({ 'TextYankPost', 'TextPutPost' }, {
  group = group,
  callback = function()
    vim.hl.hl_op({ higroup = 'Visual', timeout = 200 })
  end,
})

-- Command-line completion without pressing <Tab>. Only for `:`; searches stay
-- quiet.
autocmd('CmdlineChanged', {
  group = group,
  pattern = ':',
  callback = function()
    vim.fn.wildtrigger()
  end,
})
