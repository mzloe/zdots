local o = vim.opt

-- UI & cleanliness
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.termguicolors = true
o.laststatus = 3 -- single global statusline
o.showmode = false -- shown in mini.statusline
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.fillchars = { eob = " " } -- hide ~ on empty lines

-- Indentation
o.tabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true

-- Splits, clipboard, undo, responsiveness
o.splitright = true
o.splitbelow = true
o.clipboard = "unnamedplus"
o.undofile = true
o.updatetime = 250
o.timeoutlen = 300
