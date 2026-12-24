local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>")

map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "<leader>w", "<cmd>write<CR>")
map("n", "<leader>q", "<cmd>quit<CR>")
map("n", "<leader>d", function()
  require("ui.dashboard").open()
end)
map("n", "<leader>e", function()
  require("ui.explorer").toggle()
end)
map("n", "<leader>g", function()
  require("ui.grep").open()
end)
map("n", "<leader>fw", function()
  require("ui.grep").open({ query = vim.fn.expand("<cword>") })
end)
map("n", "<leader>t", function()
  require("ui.theme").pick()
end)
map("n", "<leader>ln", function()
  local next_state = not vim.wo.number
  vim.wo.number = next_state
  if not next_state then
    vim.wo.relativenumber = false
  elseif vim.g.relnum_enabled then
    vim.wo.relativenumber = true
  end
end)
map("n", "<leader>lr", function()
  local next_state = not vim.wo.relativenumber
  vim.g.relnum_enabled = next_state
  if next_state then
    vim.wo.number = true
  end
  vim.wo.relativenumber = next_state
end)
map("n", "<leader>pu", function()
  require("core.plugins").update()
end)
map("n", "<leader>pc", function()
  require("core.plugins").clean()
end)
