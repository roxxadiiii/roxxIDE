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
require("ui.diagnostics").setup()
require("core.lsp").setup()
require("core.format").setup()
require("core.autosave").setup()
require("core.tex").setup()
require("core.markdown").setup()
require("ui.dashboard").setup()
