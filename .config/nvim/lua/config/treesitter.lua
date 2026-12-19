-- nvim-treesitter `main` only installs parsers and queries. Highlighting and
-- folding are Neovim features and are switched on per buffer here.
local ts = require('nvim-treesitter')

-- no-op for parsers that are already installed
ts.install({ 'c', 'go', 'lua', 'markdown', 'markdown_inline', 'rust', 'toml', 'zig' })

local available ---@type table<string, true>?
local function can_install(lang)
  if not available then
    available = {}
    for _, name in ipairs(ts.get_available()) do
      available[name] = true
    end
  end
  return available[lang] == true
end

local function has_parser(lang)
  local ok, added = pcall(vim.treesitter.language.add, lang)
  return ok and added == true
end

local function start(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
    return
  end
  -- treesitter folds wherever the buffer is shown ('foldenable' stays off)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win][0].foldmethod = 'expr'
    vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then
      return
    end
    if has_parser(lang) then
      start(ev.buf, lang)
    elseif can_install(lang) then
      -- first time a filetype is seen: fetch its parser, then light up
      ts.install(lang):await(vim.schedule_wrap(function()
        if has_parser(lang) then
          start(ev.buf, lang)
        end
      end))
    end
  end,
})

-- The enclosing fn/impl/loop header stays pinned at the top while scrolling.
require('treesitter-context').setup({ max_lines = 3, multiline_threshold = 1 })
