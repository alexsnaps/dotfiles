-- nvim-treesitter `main` only installs parsers and queries. Highlighting and
-- folding are Neovim features and have to be switched on per buffer; the old
-- `highlight = { enable = true }` style options no longer exist.
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ts = require('nvim-treesitter')

    -- no-op for parsers that are already installed
    ts.install({ 'lua', 'rust', 'toml', 'zig' })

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
          -- replaces the old `auto_install = true`
          ts.install(lang):await(vim.schedule_wrap(function()
            if has_parser(lang) then
              start(ev.buf, lang)
            end
          end))
        end
      end,
    })
  end,
}
