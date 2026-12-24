local M = {}

local devicons = nil

local fallback_ext = {
  lua = "L",
  py = "P",
  js = "J",
  ts = "T",
  rs = "R",
  go = "G",
  c = "C",
  cpp = "C",
  h = "H",
  md = "M",
  json = "{}",
  toml = "T",
  yaml = "Y",
  yml = "Y",
  sh = "$",
  vim = "V",
}

function M.setup()
  local ok, mod = pcall(require, "nvim-web-devicons")
  if ok then
    devicons = mod
    devicons.setup({
      default = true,
      color_icons = true,
    })
  end
end

function M.available()
  return devicons ~= nil
end

function M.file(name)
  if devicons then
    local ext = vim.fn.fnamemodify(name, ":e")
    local icon, hl = devicons.get_icon(name, ext, { default = true })
    if icon then
      return icon, hl or "Normal"
    end
  end
  local ext = vim.fn.fnamemodify(name, ":e"):lower()
  return fallback_ext[ext] or "*", "NonText"
end

function M.dir(expanded, is_root)
  if devicons then
    if is_root then
      return "", "ExplorerRoot"
    end
    return expanded and "" or "", "ExplorerDir"
  end
  if is_root then
    return "v", "ExplorerRoot"
  end
  return expanded and "v" or ">", "ExplorerDir"
end

return M
