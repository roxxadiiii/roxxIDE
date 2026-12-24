local group = vim.api.nvim_create_augroup("core_autocmds", { clear = true })

vim.g.relnum_enabled = true

local function allows_relnum()
  return vim.g.relnum_enabled
    and vim.wo.number
    and vim.bo.buftype == ""
    and vim.bo.filetype ~= "dashboard"
    and vim.bo.filetype ~= "explorer"
end

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
  group = group,
  callback = function()
    if allows_relnum() and vim.api.nvim_get_mode().mode ~= "i" then
      vim.wo.relativenumber = true
    end
  end,
})

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
  group = group,
  callback = function()
    if vim.wo.number then
      vim.wo.relativenumber = false
    end
  end,
})
