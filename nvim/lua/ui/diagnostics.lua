local M = {}

local tid = nil

function M.setup()
  local icons_ok = require("ui.icons").available()
  local signs = {
    [vim.diagnostic.severity.ERROR] = icons_ok and "󰅚" or "E",
    [vim.diagnostic.severity.WARN] = icons_ok and "󰀪" or "W",
    [vim.diagnostic.severity.INFO] = icons_ok and "󰋽" or "I",
    [vim.diagnostic.severity.HINT] = icons_ok and "󰌶" or "H",
  }

  local ok, mod = pcall(require, "tiny-inline-diagnostic")
  if ok then
    tid = mod
    tid.setup({
      preset = icons_ok and "modern" or "nonerdfont",
      transparent_bg = true,
      transparent_cursorline = true,
      options = {
        use_icons_from_diagnostic = true,
        show_source = {
          enabled = true,
          if_many = false,
        },
        multilines = {
          enabled = true,
          always_show = false,
        },
        overflow = {
          mode = "wrap",
        },
        enable_on_insert = false,
        enable_on_select = false,
      },
    })
  end

  vim.diagnostic.config({
    virtual_text = not ok and { prefix = "●", spacing = 2 } or false,
    severity_sort = true,
    update_in_insert = false,
    float = { border = "rounded", source = true },
    signs = { text = signs },
  })
end

function M.toggle()
  if tid then
    tid.toggle()
    return
  end
  local current = vim.diagnostic.config().virtual_text
  vim.diagnostic.config({
    virtual_text = current == false and { prefix = "●", spacing = 2 } or false,
  })
end

return M
