local group = vim.api.nvim_create_augroup("core_autocmds", { clear = true })

vim.g.num_enabled = true
vim.g.relnum_enabled = true

local function is_ui_buf()
  local ft = vim.bo.filetype
  return vim.bo.buftype ~= "" or ft == "dashboard" or ft == "explorer"
end

local function sync_window_opts(insert)
  if is_ui_buf() then
    return
  end
  vim.wo.number = vim.g.num_enabled
  vim.wo.relativenumber = vim.g.num_enabled and vim.g.relnum_enabled and not insert
  vim.wo.signcolumn = "yes"
  vim.wo.cursorline = true
  vim.wo.wrap = false
end

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
  group = group,
  callback = function()
    sync_window_opts(vim.api.nvim_get_mode().mode == "i")
  end,
})

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
  group = group,
  callback = function()
    if not is_ui_buf() and vim.wo.number then
      vim.wo.relativenumber = false
    end
  end,
})
