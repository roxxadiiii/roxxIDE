local M = {}

local state_file = vim.fn.stdpath("state") .. "/theme"

local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalSB",
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "FloatFooter",
  "SignColumn",
  "SignColumnSB",
  "FoldColumn",
  "LineNr",
  "LineNrAbove",
  "LineNrBelow",
  "CursorLineNr",
  "EndOfBuffer",
  "MsgArea",
  "StatusLine",
  "StatusLineNC",
  "WinBar",
  "WinBarNC",
  "TabLine",
  "TabLineFill",
  "WinSeparator",
  "VertSplit",
  "Pmenu",
  "PmenuSbar",
}

local themes = {
  "tokyonight-night",
  "tokyonight-storm",
  "tokyonight-moon",
  "dracula",
  "rose-pine",
  "rose-pine-moon",
  "decay-dark",
  "decay-default",
  "decayce",
}

local function configure_themes()
  local ok_tokyo, tokyo = pcall(require, "tokyonight")
  if ok_tokyo then
    tokyo.setup({
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
    })
  end

  local ok_dracula, dracula = pcall(require, "dracula")
  if ok_dracula then
    dracula.setup({
      transparent_bg = true,
    })
  end

  local ok_rose, rose = pcall(require, "rose-pine")
  if ok_rose then
    rose.setup({
      styles = {
        transparency = true,
      },
    })
  end
end

function M.transparent()
  for _, name in ipairs(transparent_groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok and hl then
      hl.bg = nil
      hl.ctermbg = nil
      hl.force = true
      vim.api.nvim_set_hl(0, name, hl)
    else
      vim.api.nvim_set_hl(0, name, { bg = "NONE", ctermbg = "NONE" })
    end
  end
end

local function save_theme(name)
  local dir = vim.fs.dirname(state_file)
  vim.fn.mkdir(dir, "p")
  local f = io.open(state_file, "w")
  if f then
    f:write(name)
    f:close()
  end
end

local function load_theme()
  local f = io.open(state_file, "r")
  if not f then
    return themes[1]
  end
  local name = vim.trim(f:read("*a") or "")
  f:close()
  if name == "" then
    return themes[1]
  end
  return name
end

function M.apply(name)
  local ok = pcall(vim.cmd.colorscheme, name)
  if ok then
    save_theme(name)
  end
  M.transparent()
  return ok
end

function M.pick()
  local list = vim.deepcopy(themes)
  for _, name in ipairs(vim.fn.getcompletion("", "color")) do
    if not vim.tbl_contains(list, name) then
      list[#list + 1] = name
    end
  end
  vim.ui.select(list, { prompt = "theme:" }, function(choice)
    if choice then
      M.apply(choice)
    end
  end)
end

function M.setup()
  configure_themes()

  local group = vim.api.nvim_create_augroup("roxx_theme", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = M.transparent,
  })

  M.apply(load_theme())
end

return M
