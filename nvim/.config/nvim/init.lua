-- Pure Minimal Neovim (native vim.pack, live `ze` theming, modular for future IDE expansion)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("options")
require("keymaps")
require("theme")
require("plugins")
