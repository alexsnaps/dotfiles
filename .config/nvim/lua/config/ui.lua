-- Everything you look at: theme, messages, dashboard, explorer, statusline.

-- Theme ----------------------------------------------------------------------
require('tokyonight').setup({
  transparent = true,
  styles = {
    sidebars = 'transparent',
    floats = 'transparent',
  },
})
vim.cmd.colorscheme('tokyonight-moon')

-- Messages & command line ------------------------------------------------------
-- ui2 is Neovim's own replacement for the message grid: no hit-enter prompts,
-- messages float in the corner and fade, `g<` opens them in a pager. This is
-- what makes 'cmdheight' = 0 comfortable without noice.nvim.
require('vim._core.ui2').enable({
  msg = { targets = 'msg' },
})

-- Icons ----------------------------------------------------------------------
-- mini.icons answers for nvim-web-devicons too, so plugins that only know the
-- latter (lualine, trouble) need no second icon plugin.
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()

-- Snacks -----------------------------------------------------------------------
local function dashboard_footer()
  local ms = (vim.uv.hrtime() - vim.g.start_time) / 1e6
  local v = vim.version()
  local plugins = #vim.pack.get(nil, { info = false })
  return {
    align = 'center',
    padding = 1,
    text = {
      { ('󰏖 %d plugins via vim.pack'):format(plugins), hl = 'SnacksDashboardFooter' },
      { ('   󱐋 %.0f ms'):format(ms), hl = 'SnacksDashboardSpecial' },
      { ('    %d.%d.%d'):format(v.major, v.minor, v.patch), hl = 'SnacksDashboardFooter' },
    },
  }
end

-- Rust module directories (`foo/mod.rs`, or `foo/` next to `foo.rs`) get their own
-- icon. mini.icons only sees a directory's name, so it can't tell.
local function explorer_format(item, picker)
  local ret = Snacks.picker.format.file(item, picker)
  local path = item.dir and Snacks.picker.util.path(item)
  if path and (vim.uv.fs_stat(path .. '/mod.rs') or vim.uv.fs_stat(path .. '.rs')) then
    local glyph, hl = '\u{F107F}', 'MiniIconsOrange' -- md-folder_cog
    for _, chunk in ipairs(ret) do
      if chunk.virtual then -- the icon is the only virtual chunk in the explorer
        chunk[1], chunk[2] = Snacks.picker.util.align(glyph, 2), hl
        break
      end
    end
  end
  return ret
end

require('snacks').setup({
  bigfile = { enabled = true },
  dashboard = {
    preset = {
      header = table.concat({
        '███╗   ██╗██╗   ██╗██╗███╗   ███╗',
        '████╗  ██║██║   ██║██║████╗ ████║',
        '██╔██╗ ██║██║   ██║██║██╔████╔██║',
        '██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║',
        '██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║',
        '╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝',
      }, '\n'),
      keys = {
        { icon = ' ', key = 'f', desc = 'Find file', action = ':lua Snacks.picker.files()' },
        { icon = ' ', key = 'g', desc = 'Live grep', action = ':lua Snacks.picker.grep()' },
        { icon = ' ', key = 'e', desc = 'Recent files', action = ':lua Snacks.picker.recent()' },
        { icon = ' ', key = 's', desc = 'Git status', action = ':lua Snacks.picker.git_status()' },
        { icon = ' ', key = 'l', desc = 'Restore session', section = 'session' },
        { icon = ' ', key = 'c', desc = 'Config', action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
        { icon = '󰏖 ', key = 'u', desc = 'Update plugins', action = ':packupdate' },
        { icon = ' ', key = 'r', desc = 'Restart', action = ':restart' },
        { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
      { icon = ' ', title = 'Recent here', section = 'recent_files', cwd = true, limit = 5, indent = 2, padding = 1 },
      { icon = ' ', title = 'Projects', section = 'projects', limit = 5, indent = 2, padding = 1 },
      dashboard_footer,
    },
  },
  -- `:edit some/dir` is left to Neovim's own directory browser (|dir|); the
  -- explorer is the sidebar on `\`.
  explorer = { replace_netrw = false },
  gh = {},
  image = { enabled = true }, -- inline images in markdown, previews in pickers
  indent = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  picker = {
    sources = {
      explorer = {
        format = explorer_format,
        layout = { preset = 'sidebar', layout = { width = 30 } },
        win = {
          list = { keys = { ['\\'] = 'close' } },
        },
      },
    },
  },
  quickfile = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
})

-- `\` opens the explorer on the current file, or jumps back into it when it
-- is already open; `\` inside it closes it again. reveal() alone only moves
-- the selection, hence the explicit focus.
vim.keymap.set('n', '\\', function()
  Snacks.explorer.reveal():focus('list')
end, { desc = 'Explorer reveal', silent = true })

-- Statusline & buffer tabs ----------------------------------------------------
local function lsp_names()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    names[#names + 1] = client.name
  end
  return table.concat(names, ' ')
end

-- Breadcrumbs (module > impl > fn) for the cursor position, from the symbols
-- trouble.nvim already tracks. Built on first draw: trouble is set up later.
local symbols
local function breadcrumbs()
  symbols = symbols or require('trouble').statusline({
    mode = 'symbols',
    groups = {},
    title = false,
    filter = { range = true },
    format = '{kind_icon}{symbol.name:Normal}',
    hl_group = 'lualine_c_normal',
  })
  return symbols
end

local function recording()
  local reg = vim.fn.reg_recording()
  return reg ~= '' and ('recording @' .. reg) or ''
end

require('lualine').setup({
  options = {
    component_separators = { left = '', right = '' },
    section_separators = { left = '', right = '' },
    globalstatus = true,
    disabled_filetypes = { statusline = { 'snacks_dashboard' } },
  },
  extensions = { 'mason', 'trouble', 'quickfix' },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', 'diagnostics' },
    lualine_c = {
      { 'filename', path = 1 },
      { function() return breadcrumbs().get() end, cond = function() return breadcrumbs().has() end },
    },
    lualine_x = {
      { recording, icon = '', color = 'DiagnosticError' },
      -- there is no cmdline to show the search count in
      { 'searchcount', icon = '' },
      -- LSP work in progress (indexing, cargo check, ...), straight from Neovim
      { vim.ui.progress_status },
      -- only worth the space when they are unusual
      { 'encoding', cond = function() return vim.bo.fileencoding ~= '' and vim.bo.fileencoding ~= 'utf-8' end },
      { 'fileformat', cond = function() return vim.bo.fileformat ~= 'unix' end },
      { lsp_names, icon = '' },
      'filetype',
    },
    lualine_y = { 'progress' },
    lualine_z = { 'location' },
  },
})

-- Buffer tabs: only real, listed buffers (no pickers, no explorer).
require('mini.tabline').setup()

-- reg_recording() is still set while RecordingLeave runs, hence the schedule
vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  group = vim.api.nvim_create_augroup('statusline-recording', { clear = true }),
  callback = vim.schedule_wrap(function()
    require('lualine').refresh()
  end),
})
