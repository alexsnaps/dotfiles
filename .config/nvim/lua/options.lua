local o, g = vim.o, vim.g

-- vim.o.clipboard = 'unnamedplus' -- use system clipboard for yank

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = 'yes'
o.showcmd = false
o.showmode = false -- the statusline shows it

-- 2 spaces
o.tabstop = 2
o.softtabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.smartindent = true

o.wrap = false

-- Search ignores case until the pattern contains a capital.
o.ignorecase = true
o.smartcase = true

-- New splits open where the eye expects them: right and below.
o.splitright = true
o.splitbelow = true
o.colorcolumn = '+0'
o.textwidth = 120

-- Folds exist (treesitter where there is a parser, see config/treesitter.lua)
-- but start open.
o.foldmethod = 'syntax'
o.foldenable = false
o.foldtext = '' -- folded line keeps its syntax highlighting

-- One statusline, no command line: messages go to the ui2 message window
-- (see config/ui.lua) and the cmdline only appears while typing.
o.laststatus = 3
o.cmdheight = 0

-- Every float and popup menu gets the same border without per-plugin config.
o.winborder = 'rounded'
o.pumborder = 'rounded'
o.previewpopup = 'border:rounded' -- :pedit & co. open a float, not a split

-- Keep some context around the cursor, also at the end of the file.
o.scrolloff = 4
o.scrolloffpad = 1
o.smoothscroll = true

-- vim.o takes tables since 0.13
o.fillchars = { eob = ' ', fold = ' ', foldopen = '', foldclose = '', diff = '╱' }
o.diffopt = { 'internal', 'filler', 'closeoff', 'indent-heuristic', 'inline:char', 'linematch:60', 'algorithm:histogram' }

-- Command line completes as you type (see autocmds.lua), fuzzy, in a popup.
o.wildmode = 'noselect:lastused,full'
o.wildoptions = 'pum,fuzzy'

-- CursorHold (word highlights, blame) reacts after a quarter second.
o.updatetime = 250

-- Undo history survives restarts; browse it with :Undotree.
o.undofile = true

g.rust_recommended_style = 0
g.have_nerd_font = true
