-- Completion. Insert mode is blink.cmp; the command line is Neovim's own
-- (see 'wildmode' in options.lua and the CmdlineChanged autocmd).
local source_icons = { lsp = 'λ', buffer = 'Ω' }

require('blink.cmp').setup({
  keymap = {
    preset = 'none',
    ['<C-p>'] = { 'select_prev', 'fallback' },
    ['<C-n>'] = { 'select_next', 'fallback' },
    -- Add tab support
    ['<S-Tab>'] = { 'select_prev', 'fallback' },
    ['<Tab>'] = { 'select_next', 'fallback' },
    ['<C-S-f>'] = { 'scroll_documentation_up', 'fallback' },
    ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
    ['<C-Space>'] = { 'show', 'fallback' },
    ['<C-e>'] = { 'hide', 'fallback' },
    -- accepts the selected item, or the first one when nothing is selected
    ['<CR>'] = { 'select_and_accept', 'fallback' },
  },
  sources = {
    default = { 'lazydev', 'lsp', 'buffer' },
    providers = {
      lsp = {},                            -- from language server; also right after `.` and `::`
      buffer = { min_keyword_length = 2 }, -- source current buffer
      -- vim.* and plugin APIs while editing this config
      lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
    },
  },
  completion = {
    list = { selection = { preselect = false, auto_insert = true } },
    menu = {
      draw = {
        columns = { { 'source_icon' }, { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
        components = {
          source_icon = {
            text = function(ctx) return source_icons[ctx.source_id] or ' ' end,
            highlight = 'BlinkCmpSource',
          },
        },
      },
    },
    documentation = { auto_show = true },
    ghost_text = { enabled = true, show_without_selection = true },
  },
  -- parameter hints while typing a call
  signature = { enabled = true },
  cmdline = { enabled = false },
})
