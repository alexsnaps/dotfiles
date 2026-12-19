-- Language servers: configs from nvim-lspconfig, binaries from mason (or
-- $PATH), everything else is Neovim's own LSP client.

-- Servers -------------------------------------------------------------------
require('mason').setup() -- also puts mason's bin directory on $PATH

-- rust-analyzer is not listed: rustaceanvim starts it (from rustup/$PATH).
local servers = {
  gopls = 'gopls',
  lua_ls = 'lua-language-server',
  clangd = 'clangd',
  zls = 'zls',
}

-- Debug adapters (see config/debug.lua) and formatters, as mason package =
-- executable.
local tools = {
  codelldb = 'codelldb', -- Rust, C, C++, Zig
  delve = 'dlv',         -- Go
  taplo = 'taplo',       -- TOML
  prettier = 'prettier', -- Markdown
}

-- Install whatever is neither on $PATH nor in mason yet. Runs once per
-- machine; afterwards every executable() check passes and mason's registry
-- is never even loaded.
local missing = {}
for _, bin in pairs(servers) do
  if vim.fn.executable(bin) == 0 then
    missing[#missing + 1] = bin
  end
end
for pkg, bin in pairs(tools) do
  if vim.fn.executable(bin) == 0 then
    missing[#missing + 1] = pkg
  end
end
if #missing > 0 then
  local registry = require('mason-registry')
  registry.refresh(function()
    for _, name in ipairs(missing) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and not pkg:is_installed() and not pkg:is_installing() then
        vim.notify('mason: installing ' .. name)
        pkg:install()
      end
    end
  end)
end

vim.lsp.enable(vim.tbl_keys(servers))

-- lua_ls learns about vim.*, luv and the installed plugins on demand, so this
-- config needs no .luarc.json.
require('lazydev').setup({
  library = {
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    { path = 'snacks.nvim', words = { 'Snacks' } },
    { path = 'mini.nvim', words = { 'Mini%u' } },
  },
})

-- Features that are off by default ------------------------------------------
vim.lsp.inlay_hint.enable(true)
vim.lsp.codelens.enable(true)             -- "▶ Run | Debug", "3 implementations"; grx runs one
vim.lsp.linked_editing_range.enable(true) -- rename the closing tag with the opening one
vim.lsp.on_type_formatting.enable(true)   -- e.g. rust-analyzer re-indents on `.` and `=`

-- Diagnostics ------------------------------------------------------------------
-- A short hint at the end of the line; ]x / [x open the full message.
local severity = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true,
  signs = {
    text = {
      [severity.ERROR] = '',
      [severity.WARN] = '',
      [severity.INFO] = '',
      [severity.HINT] = '󰌵',
    },
  },
  virtual_text = { spacing = 2, prefix = '●' },
  float = { source = true },
})

-- Formatting ---------------------------------------------------------------------
-- On save and on <leader>cf: the formatter listed here if there is one,
-- otherwise the language server (rustfmt, gofmt, zig fmt, clang-format, ...).
require('conform').setup({
  formatters_by_ft = {
    toml = { 'taplo' },
    markdown = { 'prettier' },
  },
  default_format_opts = { lsp_format = 'fallback' },
  format_on_save = { timeout_ms = 2000 },
})

vim.keymap.set({ 'n', 'x' }, '<leader>cf', function()
  require('conform').format({ async = true })
end, { desc = '[C]ode [F]ormat' })

-- Per buffer --------------------------------------------------------------------
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf
    local picker = Snacks.picker
    local map = function(keys, func, desc, mode)
      mode = mode or { 'n', 'v' }
      vim.keymap.set(mode, keys, func, { buf = buf, desc = 'LSP: ' .. desc })
    end
    -- pickers take an options table, keymaps pass none
    local pick = function(source)
      return function()
        picker[source]()
      end
    end

    map('K', vim.lsp.buf.hover, 'Hover', 'n')
    map('<M-CR>', vim.lsp.buf.code_action, 'Code Actions', { 'n', 'v', 'i' })

    map('gd', pick('lsp_definitions'), '[G]oto [D]efinition')
    map('gI', pick('lsp_implementations'), '[G]oto [I]mplementation')
    map('<leader>dd', pick('diagnostics_buffer'), '[D]ocument [D]iagnostics')
    map('<leader>fd', pick('diagnostics'), '[F]ind [D]iagnostics')
    map('<leader>fr', pick('lsp_references'), '[F]ind [R]eferences')
    map('<leader>fI', pick('lsp_implementations'), '[F]ind [I]mplementations')
    map('<leader>fi', pick('lsp_incoming_calls'), '[F]ind [I]ncoming calls')
    map('<leader>fo', pick('lsp_outgoing_calls'), '[F]ind [O]utgoing calls')
    map('<leader>ds', pick('lsp_symbols'), '[D]ocument [S]ymbols')
    map('<leader>ft', pick('lsp_workspace_symbols'), 'Workspace Symbols')
    map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>rr', vim.lsp.buf.code_action, 'Code Actions')
    map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  end,
})

-- Rust ---------------------------------------------------------------------------
-- Cargo.toml: latest versions inline, completion for crate names, versions
-- and features, hover docs and "update crate" code actions (<M-CR>).
require('crates').setup({
  lsp = { enabled = true, actions = true, completion = true, hover = true },
})

-- Feature names of the workspace the current buffer belongs to.
local function cargo_features(arglead)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local ok, job = pcall(vim.system, { 'cargo', 'metadata', '--no-deps', '--format-version', '1' },
    { text = true, cwd = vim.uv.fs_stat(dir) and dir or nil })
  local res = ok and job:wait(3000)
  local decoded_ok, metadata = pcall(vim.json.decode, res and res.code == 0 and res.stdout or '')
  if not decoded_ok then
    return {}
  end
  local seen = {}
  for _, package in ipairs(metadata.packages or {}) do
    for feature in pairs(package.features or {}) do
      if vim.startswith(feature, arglead) then
        seen[feature] = true
      end
    end
  end
  local names = vim.tbl_keys(seen)
  table.sort(names)
  return names
end

-- :RustFeatures [feature...]  set the cargo features rust-analyzer checks with
vim.api.nvim_create_user_command('RustFeatures', function(opts)
  local client = vim.lsp.get_clients({ name = 'rust-analyzer' })[1]
  if not client then
    vim.notify('RustFeatures: rust-analyzer is not running', vim.log.levels.WARN)
    return
  end
  local settings = client.config.settings or {}
  settings['rust-analyzer'] = settings['rust-analyzer'] or {}
  settings['rust-analyzer'].cargo = settings['rust-analyzer'].cargo or {}
  settings['rust-analyzer'].cargo.features = opts.fargs
  client.config.settings = settings
  client:notify('workspace/didChangeConfiguration', { settings = settings })
end, { nargs = '*', complete = cargo_features, desc = 'Set the cargo features rust-analyzer checks with' })

-- Trouble ------------------------------------------------------------------------
require('trouble').setup({})

local function trouble(keys, args, desc)
  vim.keymap.set('n', keys, '<cmd>Trouble ' .. args .. '<cr>', { desc = desc })
end

trouble('<leader>xx', 'diagnostics toggle', 'Diagnostics (Trouble)')
trouble('<leader>xX', 'diagnostics toggle filter.buf=0', 'Buffer Diagnostics (Trouble)')
trouble('<leader>cs', 'symbols toggle focus=false', 'Symbols (Trouble)')
trouble('<leader>cl', 'lsp toggle focus=false win.position=right', 'LSP Definitions / references / ... (Trouble)')
trouble('<leader>xL', 'loclist toggle', 'Location List (Trouble)')
trouble('<leader>xQ', 'qflist toggle', 'Quickfix List (Trouble)')
