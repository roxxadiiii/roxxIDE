local M = {}

local function has_rg()
  return vim.fn.executable("rg") == 1
end

local function build_cmd(query, cwd, hidden)
  if has_rg() then
    local cmd = {
      "rg",
      "--vimgrep",
      "--smart-case",
      "--no-heading",
      "--color=never",
      "--max-count=100",
    }
    if hidden then
      cmd[#cmd + 1] = "--hidden"
      cmd[#cmd + 1] = "--glob"
      cmd[#cmd + 1] = "!.git"
    end
    cmd[#cmd + 1] = "--"
    cmd[#cmd + 1] = query
    cmd[#cmd + 1] = cwd
    return cmd, true
  end

  local cmd = { "grep", "-rnI", "-i" }
  if not hidden then
    cmd[#cmd + 1] = "--exclude-dir=.git"
  end
  cmd[#cmd + 1] = "--"
  cmd[#cmd + 1] = query
  cmd[#cmd + 1] = cwd
  return cmd, false
end

local function parse_line(line, cwd, is_rg)
  if line == "" then
    return nil
  end
  local path, lnum, col, text
  if is_rg then
    path, lnum, col, text = line:match("^(.-):(%d+):(%d+):(.*)$")
  else
    path, lnum, text = line:match("^(.-):(%d+):(.*)$")
    col = "1"
  end
  if not path then
    return nil
  end
  local rel = path
  if cwd and vim.startswith(path, cwd .. "/") then
    rel = path:sub(#cwd + 2)
  end
  local icons = require("ui.icons")
  local icon, icon_hl = icons.file(vim.fs.basename(path))
  local prefix = icon .. " "
  return {
    filename = path,
    lnum = tonumber(lnum) or 1,
    col = tonumber(col) or 1,
    text = text,
    icon_len = #icon,
    icon_hl = icon_hl,
    display = string.format("%s%s:%s  %s", prefix, rel, lnum, vim.trim(text)),
  }
end

local function pick_target_win(origin_win)
  if origin_win and vim.api.nvim_win_is_valid(origin_win) then
    local buf = vim.api.nvim_win_get_buf(origin_win)
    if vim.bo[buf].filetype ~= "explorer" then
      return origin_win
    end
  end
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype ~= "explorer" then
      return win
    end
  end
  return nil
end

function M.open(opts)
  opts = opts or {}
  local cwd = vim.fs.normalize(opts.cwd or vim.fn.getcwd())
  local hidden = opts.hidden or false
  local initial = opts.query or ""
  local origin_win = vim.api.nvim_get_current_win()
  local target_win = pick_target_win(origin_win)

  local total_w = math.max(50, math.min(math.floor(vim.o.columns * 0.8), 110))
  local total_h = math.max(12, math.min(math.floor(vim.o.lines * 0.7), 30))
  local col = math.floor((vim.o.columns - total_w) / 2)
  local row = math.floor((vim.o.lines - total_h) / 2)

  local engine = has_rg() and "rg" or "grep"
  local title = string.format(" grep (%s) ", engine)

  local input_buf = vim.api.nvim_create_buf(false, true)
  local list_buf = vim.api.nvim_create_buf(false, true)
  vim.bo[input_buf].buftype = "nofile"
  vim.bo[input_buf].bufhidden = "wipe"
  vim.bo[input_buf].swapfile = false
  vim.bo[list_buf].buftype = "nofile"
  vim.bo[list_buf].bufhidden = "wipe"
  vim.bo[list_buf].swapfile = false
  vim.bo[list_buf].modifiable = false

  local input_win = vim.api.nvim_open_win(input_buf, true, {
    relative = "editor",
    width = total_w,
    height = 1,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = title,
    title_pos = "center",
  })

  local list_win = vim.api.nvim_open_win(list_buf, false, {
    relative = "editor",
    width = total_w,
    height = total_h - 3,
    row = row + 3,
    col = col,
    style = "minimal",
    border = "rounded",
  })
  vim.wo[list_win].cursorline = true
  vim.wo[list_win].wrap = false

  local ns = vim.api.nvim_create_namespace("roxx_grep")
  local items = {}
  local selected = 1
  local seq = 0
  local active_proc = nil
  local timer = vim.uv.new_timer()
  local closed = false

  local function close()
    if closed then
      return
    end
    closed = true
    if timer then
      timer:stop()
      timer:close()
      timer = nil
    end
    if active_proc then
      active_proc:kill(15)
      active_proc = nil
    end
    vim.cmd.stopinsert()
    if vim.api.nvim_win_is_valid(list_win) then
      vim.api.nvim_win_close(list_win, true)
    end
    if vim.api.nvim_win_is_valid(input_win) then
      vim.api.nvim_win_close(input_win, true)
    end
  end

  local function render_list()
    if closed or not vim.api.nvim_buf_is_valid(list_buf) then
      return
    end
    local lines = {}
    for i, item in ipairs(items) do
      lines[i] = item.display
    end
    if #lines == 0 then
      selected = 1
    elseif selected > #lines then
      selected = #lines
    elseif selected < 1 then
      selected = 1
    end
    vim.bo[list_buf].modifiable = true
    vim.api.nvim_buf_set_lines(list_buf, 0, -1, false, lines)
    vim.bo[list_buf].modifiable = false
    vim.api.nvim_buf_clear_namespace(list_buf, ns, 0, -1)
    for i, item in ipairs(items) do
      local icon_end = item.icon_len or 0
      if icon_end > 0 then
        vim.api.nvim_buf_set_extmark(list_buf, ns, i - 1, 0, {
          end_col = icon_end,
          hl_group = item.icon_hl or "Normal",
        })
      end
      local sep = item.display:find("  ", icon_end + 1, true)
      if sep then
        vim.api.nvim_buf_set_extmark(list_buf, ns, i - 1, icon_end + 1, {
          end_col = sep - 1,
          hl_group = "Directory",
        })
      end
    end
    if #lines > 0 and vim.api.nvim_win_is_valid(list_win) then
      vim.api.nvim_win_set_cursor(list_win, { selected, 0 })
    end
    if vim.api.nvim_win_is_valid(list_win) then
      local footer = string.format(" %d matches ", #items)
      vim.api.nvim_win_set_config(list_win, {
        title = footer,
        title_pos = "right",
      })
    end
  end

  local function move(delta)
    if #items == 0 then
      return
    end
    selected = ((selected - 1 + delta) % #items) + 1
    if vim.api.nvim_win_is_valid(list_win) then
      vim.api.nvim_win_set_cursor(list_win, { selected, 0 })
    end
  end

  local function accept()
    local item = items[selected]
    close()
    if not item then
      return
    end
    local dest = target_win
    if dest and vim.api.nvim_win_is_valid(dest) then
      vim.api.nvim_set_current_win(dest)
    else
      vim.cmd.vsplit()
    end
    vim.cmd.edit(vim.fn.fnameescape(item.filename))
    pcall(vim.api.nvim_win_set_cursor, 0, { item.lnum, math.max(0, item.col - 1) })
    vim.cmd("normal! zz")
  end

  local function to_quickfix()
    local qf = {}
    for _, item in ipairs(items) do
      qf[#qf + 1] = {
        filename = item.filename,
        lnum = item.lnum,
        col = item.col,
        text = item.text,
      }
    end
    close()
    if #qf == 0 then
      return
    end
    vim.fn.setqflist(qf, "r")
    vim.cmd.copen()
  end

  local function run_search(query)
    seq = seq + 1
    local my_seq = seq
    if active_proc then
      active_proc:kill(15)
      active_proc = nil
    end
    if query == "" then
      items = {}
      render_list()
      return
    end
    local cmd, is_rg = build_cmd(query, cwd, hidden)
    local ok, proc = pcall(vim.system, cmd, { text = true }, function(res)
      vim.schedule(function()
        if closed or my_seq ~= seq then
          return
        end
        active_proc = nil
        local found = {}
        if res.stdout and res.stdout ~= "" then
          for line in res.stdout:gmatch("[^\r\n]+") do
            local item = parse_line(line, cwd, is_rg)
            if item then
              found[#found + 1] = item
              if #found >= 200 then
                break
              end
            end
          end
        end
        items = found
        selected = 1
        render_list()
      end)
    end)
    if ok then
      active_proc = proc
    end
  end

  local function schedule_search()
    if closed or not timer or not vim.api.nvim_buf_is_valid(input_buf) then
      return
    end
    local query = vim.api.nvim_buf_get_lines(input_buf, 0, 1, false)[1] or ""
    timer:stop()
    timer:start(80, 0, function()
      vim.schedule(function()
        if not closed then
          run_search(query)
        end
      end)
    end)
  end

  local function map(mode, lhs, fn)
    vim.keymap.set(mode, lhs, fn, { buffer = input_buf, nowait = true, silent = true })
  end

  map({ "n", "i" }, "<Esc>", close)
  map({ "n", "i" }, "<C-c>", close)
  map("n", "q", close)
  map({ "n", "i" }, "<CR>", accept)
  map({ "n", "i" }, "<C-j>", function() move(1) end)
  map({ "n", "i" }, "<C-k>", function() move(-1) end)
  map({ "n", "i" }, "<C-n>", function() move(1) end)
  map({ "n", "i" }, "<C-p>", function() move(-1) end)
  map({ "n", "i" }, "<Down>", function() move(1) end)
  map({ "n", "i" }, "<Up>", function() move(-1) end)
  map({ "n", "i" }, "<Tab>", function() move(1) end)
  map({ "n", "i" }, "<S-Tab>", function() move(-1) end)
  map({ "n", "i" }, "<C-q>", to_quickfix)

  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    buffer = input_buf,
    callback = schedule_search,
  })

  vim.api.nvim_create_autocmd("BufLeave", {
    buffer = input_buf,
    once = true,
    callback = close,
  })

  if initial ~= "" then
    vim.api.nvim_buf_set_lines(input_buf, 0, 1, false, { initial })
    run_search(initial)
  end
  vim.cmd.startinsert({ bang = true })
end

return M
