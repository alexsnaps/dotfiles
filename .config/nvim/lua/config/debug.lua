-- Debugging on nvim-dap. Adapters come from mason (config/lsp.lua):
--   Go             delve, wired up by nvim-dap-go
--   Rust           codelldb, launched through rustaceanvim, which builds the
--                  right binary or test first
--   C, C++, Zig    codelldb, asks for the executable
local dap = require('dap')

require('dap-view').setup({
  -- the panel (scopes, watches, breakpoints, REPL, ...) follows the session
  auto_toggle = true,
  -- variable values next to the code while stepping
  virtual_text = { enabled = true },
})
require('dap-go').setup()

dap.adapters.codelldb = {
  type = 'executable',
  command = 'codelldb',
}

local pick_executable = {
  name = 'Launch executable',
  type = 'codelldb',
  request = 'launch',
  program = function()
    return vim.fn.input('Executable: ', vim.fn.getcwd() .. '/', 'file')
  end,
  cwd = '${workspaceFolder}',
}
dap.configurations.c = { pick_executable }
dap.configurations.cpp = { pick_executable }
dap.configurations.zig = { pick_executable }

-- Gutter signs
local signs = {
  DapBreakpoint = { '\u{f111}', 'DiagnosticError' },
  DapBreakpointCondition = { '\u{f059}', 'DiagnosticWarn' },
  DapLogPoint = { '\u{f05a}', 'DiagnosticInfo' },
  DapBreakpointRejected = { '\u{f05e}', 'DiagnosticHint' },
  DapStopped = { '\u{f061}', 'DiagnosticOk' },
}
for name, sign in pairs(signs) do
  vim.fn.sign_define(name, { text = sign[1], texthl = sign[2], linehl = name == 'DapStopped' and 'Visual' or nil })
end

-- Keys: <leader>b for [b]reak / de[b]ug ----------------------------------------
local function map(keys, func, desc, mode)
  vim.keymap.set(mode or 'n', keys, func, { desc = 'debug: ' .. desc })
end

map('<leader>bb', dap.toggle_breakpoint, 'toggle [b]reakpoint')
map('<leader>bB', function()
  vim.ui.input({ prompt = 'Break when' }, function(condition)
    if condition and condition ~= '' then
      dap.set_breakpoint(condition)
    end
  end)
end, 'conditional [B]reakpoint')
map('<leader>bx', dap.clear_breakpoints, 'clear breakpoints')

-- Start, or continue when a session is already running. In Rust a fresh start
-- goes through rust-analyzer's list of debuggable binaries and tests.
map('<leader>bc', function()
  if not dap.session() and vim.bo.filetype == 'rust' then
    vim.cmd.RustLsp('debuggables')
  else
    dap.continue()
  end
end, 'start / [c]ontinue')
map('<leader>bl', dap.run_last, 'run [l]ast')
map('<leader>bC', dap.run_to_cursor, 'run to [C]ursor')
map('<leader>bn', dap.step_over, 'step over ([n]ext)')
map('<leader>bi', dap.step_into, 'step [i]nto')
map('<leader>bo', dap.step_out, 'step [o]ut')
map('<leader>bp', dap.pause, '[p]ause')
map('<leader>bt', dap.terminate, '[t]erminate')

map('<leader>bv', function() require('dap-view').toggle() end, 'toggle [v]iew')
map('<leader>be', function() require('dap.ui.widgets').hover() end, '[e]valuate under cursor / selection', { 'n', 'x' })
map('<leader>bw', function() require('dap-view').add_expr() end, '[w]atch under cursor / selection', { 'n', 'x' })
