-- Completion. Replaces nvim-cmp + cmp-nvim-lsp + cmp-buffer, which still call
-- APIs that are deprecated (and partly removed in Nvim 0.14); the previous
-- setup is kept in cmp.lua.not. Keys and behaviour mirror the old config.
local source_icons = { lsp = 'λ', buffer = 'Ω' }

return {
  "saghen/blink.cmp",
  version = "1.*", -- release tags ship a prebuilt fuzzy matcher
  ---@module "blink.cmp"
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      preset = "none",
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
      default = { 'lsp', 'buffer' },
      providers = {
        lsp = { min_keyword_length = 3 },    -- from language server
        buffer = { min_keyword_length = 2 }, -- source current buffer
      },
    },
    completion = {
      list = { selection = { preselect = false, auto_insert = true } },
      menu = {
        border = 'rounded',
        draw = {
          columns = { { 'source_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
          components = {
            source_icon = {
              text = function(ctx) return source_icons[ctx.source_id] or ' ' end,
              highlight = 'BlinkCmpSource',
            },
          },
        },
      },
      documentation = {
        auto_show = true,
        window = { border = 'rounded' },
      },
      ghost_text = { enabled = true, show_without_selection = true },
    },
    -- keep Neovim's own command-line completion, as before
    cmdline = { enabled = false },
  },
}
