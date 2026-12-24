local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.termguicolors = true
opt.undofile = true
opt.swapfile = false
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.wrap = false
opt.scrolloff = 6
opt.cursorline = true
opt.laststatus = 3
opt.showmode = false
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
if vim.fn.exists("+autocomplete") == 1 then
  opt.autocomplete = true
end
if vim.fn.exists("+pumborder") == 1 then
  opt.pumborder = "rounded"
end
opt.shortmess:append("I")

if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep --smart-case"
  opt.grepformat = "%f:%l:%c:%m"
end
