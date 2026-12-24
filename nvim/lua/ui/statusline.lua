local M = {}

local modes = {
  n = { "NORMAL", "StlModeNormal" },
  no = { "NORMAL", "StlModeNormal" },
  nov = { "NORMAL", "StlModeNormal" },
  noV = { "NORMAL", "StlModeNormal" },
  ["no\22"] = { "NORMAL", "StlModeNormal" },
  niI = { "NORMAL", "StlModeNormal" },
  niR = { "NORMAL", "StlModeNormal" },
  niV = { "NORMAL", "StlModeNormal" },
  nt = { "NORMAL", "StlModeNormal" },
  i = { "INSERT", "StlModeInsert" },
  ic = { "INSERT", "StlModeInsert" },
  ix = { "INSERT", "StlModeInsert" },
  v = { "VISUAL", "StlModeVisual" },
  vs = { "VISUAL", "StlModeVisual" },
  V = { "V-LINE", "StlModeVisual" },
  Vs = { "V-LINE", "StlModeVisual" },
  ["\22"] = { "V-BLOCK", "StlModeVisual" },
  ["\22s"] = { "V-BLOCK", "StlModeVisual" },
  s = { "SELECT", "StlModeVisual" },
  S = { "S-LINE", "StlModeVisual" },
  ["\19"] = { "S-BLOCK", "StlModeVisual" },
  R = { "REPLACE", "StlModeReplace" },
  Rc = { "REPLACE", "StlModeReplace" },
  Rx = { "REPLACE", "StlModeReplace" },
  Rv = { "V-REPLACE", "StlModeReplace" },
  c = { "COMMAND", "StlModeCommand" },
  cv = { "COMMAND", "StlModeCommand" },
  ce = { "COMMAND", "StlModeCommand" },
  r = { "PROMPT", "StlModeCommand" },
  rm = { "MORE", "StlModeCommand" },
  ["r?"] = { "CONFIRM", "StlModeCommand" },
  ["!"] = { "SHELL", "StlModeTerm" },
  t = { "TERM", "StlModeTerm" },
}

local git_cache = {}
local git_pending = {}

local function get_fg(name, fallback)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  if ok and hl and hl.fg then
    return hl.fg
  end
  return fallback
end

local function set_highlights()
  local is_light = vim.o.background == "light"
  local pill_fg = is_light and 0xFFFFFF or 0x11111B
  local normal_fg = get_fg("Normal", is_light and 0x1E1E2E or 0xCDD6F4)
  local muted_fg = get_fg("Comment", get_fg("NonText", 0x6C7086))

  local mode_colors = {
    StlModeNormal = get_fg("Function", 0x89B4FA),
    StlModeInsert = get_fg("String", 0xA6E3A1),
    StlModeVisual = get_fg("Special", 0xCBA6F7),
    StlModeReplace = get_fg("DiagnosticError", 0xF38BA8),
    StlModeCommand = get_fg("DiagnosticWarn", 0xF9E2AF),
    StlModeTerm = get_fg("Type", 0x94E2D5),
  }

  for name, bg in pairs(mode_colors) do
    vim.api.nvim_set_hl(0, name, { fg = pill_fg, bg = bg, bold = true })
    vim.api.nvim_set_hl(0, name .. "Cap", { fg = bg, bg = "NONE" })
  end

  vim.api.nvim_set_hl(0, "StlFile", { fg = normal_fg, bg = "NONE", bold = true })
  vim.api.nvim_set_hl(0, "StlMuted", { fg = muted_fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlGit", { fg = get_fg("Constant", 0xFAB387), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlMod", { fg = get_fg("DiagnosticWarn", 0xF9E2AF), bg = "NONE", bold = true })
  vim.api.nvim_set_hl(0, "StlRO", { fg = get_fg("DiagnosticError", 0xF38BA8), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlErr", { fg = get_fg("DiagnosticError", 0xF38BA8), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlWarn", { fg = get_fg("DiagnosticWarn", 0xF9E2AF), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlInfo", { fg = get_fg("DiagnosticInfo", 0x89DCEB), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlHint", { fg = get_fg("DiagnosticHint", 0x94E2D5), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlFt", { fg = get_fg("Type", 0x89DCEB), bg = "NONE" })
  vim.api.nvim_set_hl(0, "StlPos", { fg = get_fg("Function", 0x89B4FA), bg = "NONE", bold = true })
  vim.api.nvim_set_hl(0, "StatusLine", { fg = normal_fg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "StatusLineNC", { fg = muted_fg, bg = "NONE" })
end

local function refresh_git(dir)
  if not dir or dir == "" or git_pending[dir] then
    return
  end
  if vim.fn.executable("git") ~= 1 then
    git_cache[dir] = ""
    return
  end
  git_pending[dir] = true
  vim.system(
    { "git", "-C", dir, "rev-parse", "--abbrev-ref", "HEAD" },
    { text = true },
    function(res)
      vim.schedule(function()
        git_pending[dir] = nil
        local branch = ""
        if res.code == 0 and res.stdout then
          branch = vim.trim(res.stdout)
        end
        if git_cache[dir] ~= branch then
          git_cache[dir] = branch
          vim.cmd.redrawstatus()
        end
      end)
    end
  )
end

local function git_branch()
  local file = vim.api.nvim_buf_get_name(0)
  local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
  if git_cache[dir] == nil then
    git_cache[dir] = ""
    refresh_git(dir)
  end
  return git_cache[dir] or ""
end

local function mode_segment(icons_ok)
  local info = modes[vim.api.nvim_get_mode().mode] or { "NORMAL", "StlModeNormal" }
  local label, hl = info[1], info[2]
  if icons_ok then
    return string.format("%%#%sCap#%%#%s# %s %%#%sCap#%%*", hl, hl, label, hl)
  end
  return string.format("%%#%s# %s %%*", hl, label)
end

local function file_segment(icons)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return "%#StlMuted#[no name]%*"
  end
  local rel = vim.fn.fnamemodify(name, ":."):gsub("%%", "%%%%")
  local base = vim.fs.basename(name)
  local icon, icon_hl = icons.file(base)
  local parts = { string.format("%%#%s#%s%%* %%#StlFile#%s%%*", icon_hl, icon, rel) }
  if vim.bo.modified then
    parts[#parts + 1] = "%#StlMod#●%*"
  end
  if vim.bo.readonly or not vim.bo.modifiable then
    local lock = icons.available() and "󰌾" or "RO"
    parts[#parts + 1] = "%#StlRO#" .. lock .. "%*"
  end
  return table.concat(parts, " ")
end

local function git_segment(icons_ok)
  local branch = git_branch()
  if branch == "" then
    return ""
  end
  local icon = icons_ok and "󰘬 " or "git:"
  return "%#StlGit#" .. icon .. branch .. "%*"
end

local function diagnostics_segment(icons_ok)
  local counts = vim.diagnostic.count(0)
  local err = counts[vim.diagnostic.severity.ERROR] or 0
  local warn = counts[vim.diagnostic.severity.WARN] or 0
  local info = counts[vim.diagnostic.severity.INFO] or 0
  local hint = counts[vim.diagnostic.severity.HINT] or 0
  local parts = {}
  if err > 0 then
    parts[#parts + 1] = string.format("%%#StlErr#%s%d%%*", icons_ok and "󰅚 " or "E:", err)
  end
  if warn > 0 then
    parts[#parts + 1] = string.format("%%#StlWarn#%s%d%%*", icons_ok and "󰀪 " or "W:", warn)
  end
  if info > 0 then
    parts[#parts + 1] = string.format("%%#StlInfo#%s%d%%*", icons_ok and "󰋽 " or "I:", info)
  end
  if hint > 0 then
    parts[#parts + 1] = string.format("%%#StlHint#%s%d%%*", icons_ok and "󰌶 " or "H:", hint)
  end
  return table.concat(parts, " ")
end

local function meta_segment()
  local parts = {}
  local enc = vim.bo.fileencoding
  if enc ~= "" and enc ~= "utf-8" then
    parts[#parts + 1] = enc
  end
  local ff = vim.bo.fileformat
  if ff ~= "" and ff ~= "unix" then
    parts[#parts + 1] = ff
  end
  if #parts == 0 then
    return ""
  end
  return "%#StlMuted#" .. table.concat(parts, " ") .. "%*"
end

local function filetype_segment(icons)
  local ft = vim.bo.filetype
  if ft == "" then
    return ""
  end
  local name = vim.api.nvim_buf_get_name(0)
  local icon, icon_hl = icons.file(name ~= "" and vim.fs.basename(name) or ("file." .. ft))
  return string.format("%%#%s#%s%%* %%#StlFt#%s%%*", icon_hl, icon, ft)
end

local function pos_segment(icons_ok)
  if icons_ok then
    return "%#StlMuted#%l:%c%*  %#StlPos#󰦨 %P%*"
  end
  return "%#StlMuted#%l:%c%*  %#StlPos#%P%*"
end

function M.render()
  local icons = require("ui.icons")
  local icons_ok = icons.available()
  local ft = vim.bo.filetype

  if ft == "dashboard" then
    local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
    local icon = icons_ok and "󰉋 " or ""
    return " " .. mode_segment(icons_ok) .. "%=%#StlMuted#" .. icon .. cwd .. "%* "
  end

  if ft == "explorer" then
    local icon = icons_ok and "󰉋 " or ""
    return "%#StlFt# " .. icon .. "explorer%*"
  end

  local left = { mode_segment(icons_ok), file_segment(icons) }
  local git = git_segment(icons_ok)
  if git ~= "" then
    left[#left + 1] = git
  end

  local right = {}
  local diag = diagnostics_segment(icons_ok)
  if diag ~= "" then
    right[#right + 1] = diag
  end
  local meta = meta_segment()
  if meta ~= "" then
    right[#right + 1] = meta
  end
  local ft_seg = filetype_segment(icons)
  if ft_seg ~= "" then
    right[#right + 1] = ft_seg
  end
  right[#right + 1] = pos_segment(icons_ok)

  return " " .. table.concat(left, "  ") .. "%=" .. table.concat(right, "  ") .. " "
end

function M.setup()
  set_highlights()
  vim.o.statusline = "%!v:lua.require('ui.statusline').render()"

  local group = vim.api.nvim_create_augroup("roxx_statusline", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_highlights,
  })

  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "DirChanged", "ShellCmdPost" }, {
    group = group,
    callback = function()
      local file = vim.api.nvim_buf_get_name(0)
      local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
      refresh_git(dir)
    end,
  })
end

return M
