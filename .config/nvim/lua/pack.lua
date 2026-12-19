-- Plugins, managed by the built-in vim.pack (no plugin-manager plugin).
--
--   :packupdate            review + apply updates (:write confirms, :quit discards)
--   :packupdate ++offline  browse what is installed
--   :packdel ++all         delete everything that is no longer listed below
--
-- Revisions are pinned in nvim-pack-lock.json next to init.lua; put that file
-- under version control and a second machine gets the exact same plugins.

local function gh(repo)
  return 'https://github.com/' .. repo
end

-- Build steps. Must be registered before the first vim.pack.add() so that they
-- also run for a fresh install.
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('pack-hooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      -- parsers have to match the queries that came with the update
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      require('nvim-treesitter').update()
    end
  end,
})

vim.pack.add({
  -- look
  gh('folke/tokyonight.nvim'),
  gh('nvim-lualine/lualine.nvim'),

  -- the swiss army knives
  gh('folke/snacks.nvim'),
  gh('nvim-mini/mini.nvim'),

  -- completion; release tags ship a prebuilt fuzzy matcher
  { src = gh('saghen/blink.cmp'), version = vim.version.range('1') },

  -- language servers
  gh('neovim/nvim-lspconfig'),
  gh('mason-org/mason.nvim'),
  { src = gh('mrcjkb/rustaceanvim'), version = vim.version.range('9') },
  gh('folke/lazydev.nvim'),
  gh('folke/trouble.nvim'),
  gh('stevearc/conform.nvim'),
  gh('saecki/crates.nvim'),

  -- treesitter: `main` only installs parsers, Neovim does the rest
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' },
  gh('nvim-treesitter/nvim-treesitter-context'),
  { src = gh('nvim-treesitter/nvim-treesitter-textobjects'), version = 'main' }, -- queries for af/if/ac/ic
  gh('Wansmer/treesj'),

  -- git
  gh('lewis6991/gitsigns.nvim'),

  -- debugging
  gh('mfussenegger/nvim-dap'),
  gh('igorlfs/nvim-dap-view'),
  gh('leoluz/nvim-dap-go'),

  -- tests
  gh('nvim-neotest/neotest'),
  gh('nvim-neotest/nvim-nio'),  -- neotest dependency
  gh('nvim-lua/plenary.nvim'),  -- neotest dependency
  gh('fredrikaverpil/neotest-golang'),

  -- editing
  gh('folke/persistence.nvim'),
  gh('NMAC427/guess-indent.nvim'),
  gh('monaqa/dial.nvim'),
  gh('MeanderingProgrammer/render-markdown.nvim'),
  gh('dstein64/vim-startuptime'),
}, { confirm = false })

-- Plugins that ship with Neovim but are opt-in.
vim.cmd.packadd('nvim.undotree') -- :Undotree
vim.cmd.packadd('nvim.difftool') -- :DiffTool {left} {right}
