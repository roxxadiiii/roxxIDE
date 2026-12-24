local M = {}

local art = {
":.::::::.:.::....:.=#%@@%@@@@@@@%=%%%*+%%++:*::::..:.::::..::...:..::.:::...::+=:-*@%@@@@@@%",
":=====-:-=+*@@@@@@#+----:--:---:=***%@%#%@@%@@%@###**=+++*+++**+*++-==+#@@@@@@@@@@@@@@@@@@@@",
":===-:=%%@@@@#+-::===+++++****#***+++++**#%#@@@@%%%#*++=++++**+++**#@@@@@@@@@@@@@@@@@@@@@@@@",
".=--+#@@%*+-:--===+==+++*+#*****####*#**++++*##%##%*****+**+*++**#@@@@@@@@@@@#%**#%@@@@@@@@@",
":=+*##+-:---====+=++##**#*********##%####***++=+++****++++++****%@@@@@@%+*++++*+++==*@@@@@@@",
":+===-===+=+++****#*+*+*##@@@@@@%%#*##%%%%###*****++****+************+**###*+******++@@@@@@@",
":+++==+=+*++###**#@@@@@@@@@@@@@@@@@@%#####%##*******+++++++##*##%%%%%#**####******#%+@@@@@@@",
":===+**####%###@@@@=:.:::::::-==++*#%@@#####%##****+*+++++***##%%%%%@@@@@@@@@@@@@@%%#@@@@@@@",
":+*######%%%@@@%:::.:-@@@@@@@@@@#****#%@%#%@@##**+*+++++*****#@@%@@%+===-==:::-*@@@%@@@@@@@@",
":**+*##%%###*::-*@@@@@@@@@@@@@*@@@@@#**#%@@%%%%#****++++++=**%@@%#+#@@@@@@@@@@@*+#%#@@@@@@@@",
".*#%%%###*%@@@@@@@#+@@.@@@@*@@-:--*@@@@##%%%####+*++==-======#@%@@@@+@*@@#::=+%@@@%@@@@@@@@@",
".=+=+=**%*##*=..:=*#@@@@@@@@@#:-=+*#*@@@@@%+++##*#*----==-====@@@@@@@@%#@@+=++#@@@%%%%@@@@@@",
":==+=========-=:-:::::::=+##%@@@@@@@@@@%#*@@**###*---===-===-::@@@@@@@@@%:-+%@@@@%#@@@@@@@@@",
":====+===++**%@@@#**====**++*+****##*#*#@@##**=+-:--=========+-.*@*+-+=+*@@@@***#%#@@@@@@@@@",
".=+=====+++++===+#@@@@@@%#%#%%@%@@%%@@@@@#*++=++-==+====-===-===:#@@%@%%###*###%@###@@@@@@@@",
":======+=+=====+++=++##%@@@@@@@%%#%#%**+===++++*+++===========-=--@@@@@%##%###%%%%+=#@@@@@@@",
":::..::::::::.::.:.::::.:::.:.::.::::.:.:::..:..::.:..:.::.:.:::::::.:::---==-:::::::=@@@@@@",
}

local function open_file()
  local path = vim.fn.input("open: ", "", "file")
  if path ~= "" then
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
end

local function open_recent()
  local files = {}
  for _, f in ipairs(vim.v.oldfiles) do
    if vim.fn.filereadable(f) == 1 then
      files[#files + 1] = f
      if #files >= 15 then
        break
      end
    end
  end
  if #files == 0 then
    vim.notify("No recent files", vim.log.levels.INFO)
    return
  end
  vim.ui.select(files, { prompt = "recent:" }, function(choice)
    if choice then
      vim.cmd.edit(vim.fn.fnameescape(choice))
    end
  end)
end

local buttons = {
  {
    key = "n",
    label = "new file",
    action = function()
      vim.cmd.enew()
    end,
  },
  {
    key = "f",
    label = "open file",
    action = open_file,
  },
  {
    key = "e",
    label = "explorer",
    action = function()
      require("ui.explorer").open()
    end,
  },
  {
    key = "g",
    label = "grep",
    action = function()
      require("ui.grep").open()
    end,
  },
  {
    key = "r",
    label = "recent files",
    action = open_recent,
  },
  {
    key = "c",
    label = "config",
    action = function()
      vim.cmd.edit(vim.fn.stdpath("config") .. "/init.lua")
    end,
  },
  {
    key = "t",
    label = "theme",
    action = function()
      require("ui.theme").pick()
    end,
  },
  {
    key = "u",
    label = "update plugins",
    action = function()
      require("core.plugins").update()
    end,
  },
  {
    key = "q",
    label = "quit",
    action = function()
      vim.cmd.qa()
    end,
  },
}

local ns = vim.api.nvim_create_namespace("roxx_dashboard")
local active_buf = nil
local from_stdin = false
local startup_ms = nil

local function set_highlights()
  vim.api.nvim_set_hl(0, "DashboardArt", { link = "Function", default = true })
  vim.api.nvim_set_hl(0, "DashboardKey", { link = "Special", default = true })
  vim.api.nvim_set_hl(0, "DashboardText", { link = "Normal", default = true })
  vim.api.nvim_set_hl(0, "DashboardFooter", { link = "NonText", default = true })
end

local function center_pad(line, width)
  local w = vim.fn.strdisplaywidth(line)
  local pad = math.max(0, math.floor((width - w) / 2))
  return string.rep(" ", pad), pad
end

local function render(buf)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end

  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)

  local version = vim.version()
  local footer = string.format(
    "nvim %d.%d.%d",
    version.major,
    version.minor,
    version.patch
  )
  if startup_ms then
    footer = string.format("%s  ·  %.1f ms", footer, startup_ms)
  end

  local btn_lines = {}
  local max_btn = 0
  for i, b in ipairs(buttons) do
    btn_lines[i] = string.format("[%s]  %s", b.key, b.label)
    local w = vim.fn.strdisplaywidth(btn_lines[i])
    if w > max_btn then
      max_btn = w
    end
  end

  local content_height = #art + 2 + #buttons + 2 + 1
  local top_pad = math.max(1, math.floor((height - content_height) / 2))

  local lines = {}
  local hls = {}

  for _ = 1, top_pad do
    lines[#lines + 1] = ""
  end

  local art_max = 0
  for _, line in ipairs(art) do
    local w = vim.fn.strdisplaywidth(line)
    if w > art_max then
      art_max = w
    end
  end
  local art_pad = string.rep(" ", math.max(0, math.floor((width - art_max) / 2)))
  for _, line in ipairs(art) do
    local row = #lines
    lines[#lines + 1] = art_pad .. line
    hls[#hls + 1] = { row, #art_pad, -1, "DashboardArt" }
  end

  lines[#lines + 1] = ""
  lines[#lines + 1] = ""

  local btn_pad = string.rep(" ", math.max(0, math.floor((width - max_btn) / 2)))
  for _, line in ipairs(btn_lines) do
    local row = #lines
    lines[#lines + 1] = btn_pad .. line
    local key_start = #btn_pad
    local key_end = key_start + 3
    hls[#hls + 1] = { row, key_start, key_end, "DashboardKey" }
    hls[#hls + 1] = { row, key_end, -1, "DashboardText" }
  end

  lines[#lines + 1] = ""
  lines[#lines + 1] = ""

  local f_pad = center_pad(footer, width)
  local f_row = #lines
  lines[#lines + 1] = f_pad .. footer
  hls[#hls + 1] = { f_row, #f_pad, -1, "DashboardFooter" }

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  for _, hl in ipairs(hls) do
    vim.api.nvim_buf_set_extmark(buf, ns, hl[1], hl[2], {
      end_col = hl[3] == -1 and #lines[hl[1] + 1] or hl[3],
      hl_group = hl[4],
    })
  end
end

local function configure_buffer(buf)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "dashboard"

  local win = vim.fn.bufwinid(buf)
  if win ~= -1 then
    vim.wo[win].number = false
    vim.wo[win].relativenumber = false
    vim.wo[win].signcolumn = "no"
    vim.wo[win].foldcolumn = "0"
    vim.wo[win].cursorline = false
    vim.wo[win].list = false
    vim.wo[win].colorcolumn = ""
    vim.wo[win].wrap = false
    vim.wo[win].statuscolumn = ""
  end

  for _, b in ipairs(buttons) do
    vim.keymap.set("n", b.key, b.action, {
      buffer = buf,
      nowait = true,
      silent = true,
    })
  end
end

function M.open()
  set_highlights()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].filetype = "dashboard"
  active_buf = buf
  vim.api.nvim_set_current_buf(buf)
  configure_buffer(buf)
  render(buf)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("roxx_dashboard", { clear = true })

  vim.api.nvim_create_autocmd("StdinReadPre", {
    group = group,
    callback = function()
      from_stdin = true
    end,
  })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_highlights,
  })

  vim.api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      if active_buf and vim.api.nvim_buf_is_valid(active_buf) then
        render(active_buf)
      end
    end,
  })

  vim.api.nvim_create_autocmd("UIEnter", {
    group = group,
    once = true,
    callback = function()
      if vim.g.start_time then
        startup_ms = (vim.uv.hrtime() - vim.g.start_time) / 1e6
      end
      if from_stdin or vim.fn.argc() ~= 0 then
        return
      end
      if vim.fn.expand("%") ~= "" or vim.fn.line2byte("$") ~= -1 then
        return
      end
      M.open()
    end,
  })
end

return M
