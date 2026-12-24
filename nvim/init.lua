vim.loader.enable()

vim.g.start_time = vim.uv.hrtime()
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("core.options")
require("core.keymaps")
require("core.autocmds")
require("core.plugins")
require("ui.icons").setup()
require("ui.theme").setup()
require("ui.statusline").setup()
require("core.lsp").setup()
require("ui.dashboard").setup()
