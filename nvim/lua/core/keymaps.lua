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
  local next_state = not vim.g.num_enabled
  vim.g.num_enabled = next_state
  vim.wo.number = next_state
  vim.wo.relativenumber = next_state and vim.g.relnum_enabled
end)
map("n", "<leader>lr", function()
  local next_state = not vim.g.relnum_enabled
  vim.g.relnum_enabled = next_state
  if next_state then
    vim.g.num_enabled = true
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
map("n", "<leader>lm", "<cmd>Mason<CR>")
map("n", "<leader>ld", function()
  vim.diagnostic.open_float({ border = "rounded" })
end)
map("n", "<leader>le", function()
  require("ui.diagnostics").toggle()
end)
map("n", "<leader>lc", function()
  vim.lsp.document_color.enable(not vim.lsp.document_color.is_enabled())
end)
map("n", "<leader>lf", function()
  require("core.format").format()
end)
map("n", "<leader>as", function()
  require("core.autosave").toggle()
end)
map("n", "<leader>af", function()
  require("core.format").toggle()
end)
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end)
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end)
map("i", "<Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })
map("i", "<S-Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  return "<CR>"
end, { expr = true })
