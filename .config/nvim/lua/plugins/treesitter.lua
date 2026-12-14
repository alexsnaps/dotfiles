return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    -- The main branch only manages parsers; highlighting is started per buffer below.
    -- Installing needs the tree-sitter CLI (brew install tree-sitter-cli).
    local ts = require("nvim-treesitter")
    ts.install({ "lua", "rust", "toml", "zig", "go" })

    local function start(buf)
      if not (vim.api.nvim_buf_is_loaded(buf) and pcall(vim.treesitter.start, buf)) then
        return false
      end
      -- Regex syntax is now off, so fold with treesitter too. Scheduled so it runs
      -- after the FileType autocmd in opts.lua that sets foldmethod=syntax.
      vim.schedule(function()
        for _, win in ipairs(vim.fn.win_findbuf(buf)) do
          if not vim.wo[win].diff then
            vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.wo[win][0].foldmethod = "expr"
          end
        end
      end)
      return true
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
      callback = function(event)
        if start(event.buf) then
          return
        end
        -- No parser yet: install it if there is one, then start highlighting
        local lang = vim.treesitter.language.get_lang(event.match)
        if lang and vim.tbl_contains(ts.get_available(), lang) then
          ts.install(lang):await(vim.schedule_wrap(function()
            start(event.buf)
          end))
        end
      end,
    })
  end,
}
