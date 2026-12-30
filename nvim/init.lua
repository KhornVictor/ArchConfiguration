-- ~/.config/nvim/init.lua

-- Make sure to set `mapleader` before loading lazy.nvim
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Load general settings and keymaps
require("config.options")
require("config.keymaps")

-- Load lazy.nvim
require("config.lazy")