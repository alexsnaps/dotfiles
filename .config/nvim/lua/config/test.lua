-- Tests from the editor, on neotest: pass/fail signs in the gutter, failures
-- as diagnostics on the asserting line, output on demand.
--   Rust   through rust-analyzer's runnables (rustaceanvim)
--   Go     neotest-golang
local neotest = require('neotest')

neotest.setup({
  adapters = {
    require('rustaceanvim.neotest'),
    require('neotest-golang')({}),
  },
})

local function map(keys, func, desc)
  vim.keymap.set('n', keys, func, { desc = 'test: ' .. desc })
end

map('<leader>tt', function() neotest.run.run() end, 'run neares[t]')
map('<leader>tf', function() neotest.run.run(vim.fn.expand('%')) end, 'run [f]ile')
map('<leader>ta', function() neotest.run.run(vim.uv.cwd()) end, 'run [a]ll')
map('<leader>tl', function() neotest.run.run_last() end, 'run [l]ast')
-- same breakpoints and <leader>b* keys as any other debug session
map('<leader>td', function() neotest.run.run({ strategy = 'dap' }) end, '[d]ebug nearest')
map('<leader>tx', function() neotest.run.stop() end, 'stop')
map('<leader>ts', function() neotest.summary.toggle() end, 'toggle [s]ummary')
map('<leader>to', function() neotest.output.open({ enter = true, auto_close = true }) end, 'show [o]utput')
map('<leader>tO', function() neotest.output_panel.toggle() end, 'toggle [O]utput panel')
