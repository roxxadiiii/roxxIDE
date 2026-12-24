local M = {}

local state = {
  root = vim.fn.getcwd(),
  win = nil,
  buf = nil,
  expanded = {},
  nodes = {},
  show_hidden = false,
  width = 32,
}

local ns = vim.api.nvim_create_namespace("roxx_explorer")

local function set_highlights()
  vim.api.nvim_set_hl(0, "ExplorerRoot", { link = "Function", default = true })
  vim.api.nvim_set_hl(0, "ExplorerDir", { link = "Directory", default = true })
  vim.api.nvim_set_hl(0, "ExplorerFile", { link = "Normal", default = true })
  vim.api.nvim_set_hl(0, "ExplorerHidden", { link = "NonText", default = true })
end

local function is_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
    and state.buf ~= nil and vim.api.nvim_buf_is_valid(state.buf)
end

local function read_dir(dir)
  local dirs = {}
  local files = {}
  local fd = vim.uv.fs_scandir(dir)
  if not fd then
    return dirs, files
  end
  while true do
    local name, kind = vim.uv.fs_scandir_next(fd)
    if not name then
      break
    end
    if state.show_hidden or not vim.startswith(name, ".") then
      local full = vim.fs.joinpath(dir, name)
      if not kind then
        local st = vim.uv.fs_stat(full)
        kind = st and st.type or "file"
      end
      if kind == "directory" then
        dirs[#dirs + 1] = { name = name, path = full, is_dir = true }
      else
        files[#files + 1] = { name = name, path = full, is_dir = false }
      end
    end
  end
  table.sort(dirs, function(a, b) return a.name:lower() < b.name:lower() end)
  table.sort(files, function(a, b) return a.name:lower() < b.name:lower() end)
  return dirs, files
end

local function collect(dir, depth, out)
  local dirs, files = read_dir(dir)
  for _, d in ipairs(dirs) do
    d.depth = depth
    out[#out + 1] = d
    if state.expanded[d.path] then
      collect(d.path, depth + 1, out)
    end
  end
  for _, f in ipairs(files) do
    f.depth = depth
    out[#out + 1] = f
  end
end

local function render(keep_path)
  if not is_open() then
    return
  end
  local prev_line = vim.api.nvim_win_get_cursor(state.win)[1]
  local nodes = {
    {
      name = vim.fn.fnamemodify(state.root, ":t"),
      path = state.root,
      is_dir = true,
      is_root = true,
      depth = 0,
    },
  }
  collect(state.root, 1, nodes)
  state.nodes = nodes

  local icons = require("ui.icons")
  local lines = {}
  local hls = {}
  local target_row = prev_line

  for i, node in ipairs(nodes) do
    if keep_path and node.path == keep_path then
      target_row = i
    end
    if node.is_root then
      local icon, icon_hl = icons.dir(true, true)
      local label = node.name ~= "" and node.name or state.root
      lines[i] = icon .. " " .. label .. "/"
      hls[#hls + 1] = { i - 1, 0, #icon, icon_hl }
      hls[#hls + 1] = { i - 1, #icon + 1, #lines[i], "ExplorerRoot" }
    else
      local indent = string.rep("  ", node.depth)
      local hidden = vim.startswith(node.name, ".")
      if node.is_dir then
        local expanded = state.expanded[node.path] == true
        local icon, icon_hl = icons.dir(expanded, false)
        lines[i] = indent .. icon .. " " .. node.name .. "/"
        local name_hl = hidden and "ExplorerHidden" or "ExplorerDir"
        hls[#hls + 1] = { i - 1, #indent, #indent + #icon, hidden and "ExplorerHidden" or icon_hl }
        hls[#hls + 1] = { i - 1, #indent + #icon + 1, #lines[i], name_hl }
      else
        local icon, icon_hl = icons.file(node.name)
        lines[i] = indent .. icon .. " " .. node.name
        local name_hl = hidden and "ExplorerHidden" or "ExplorerFile"
        hls[#hls + 1] = { i - 1, #indent, #indent + #icon, hidden and "ExplorerHidden" or icon_hl }
        hls[#hls + 1] = { i - 1, #indent + #icon + 1, #lines[i], name_hl }
      end
    end
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.bo[state.buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)

  for _, h in ipairs(hls) do
    vim.api.nvim_buf_set_extmark(state.buf, ns, h[1], h[2], {
      end_col = h[3],
      hl_group = h[4],
    })
  end

  local clamped = math.max(1, math.min(target_row, #lines))
  vim.api.nvim_win_set_cursor(state.win, { clamped, 0 })
end

local function current_node()
  if not is_open() then
    return nil
  end
  local row = vim.api.nvim_win_get_cursor(state.win)[1]
  return state.nodes[row]
end

local function current_dir()
  local node = current_node()
  if not node then
    return state.root
  end
  if node.is_dir then
    return node.path
  end
  return vim.fs.dirname(node.path)
end

local function open_file(path)
  local target = nil
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if win ~= state.win then
      target = win
      break
    end
  end
  if target then
    vim.api.nvim_set_current_win(target)
  else
    vim.cmd.vsplit()
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
end

local function activate()
  local node = current_node()
  if not node then
    return
  end
  if node.is_root then
    render(node.path)
    return
  end
  if node.is_dir then
    state.expanded[node.path] = not state.expanded[node.path]
    render(node.path)
  else
    open_file(node.path)
  end
end

local function collapse_or_up()
  local node = current_node()
  if not node then
    return
  end
  if node.is_root then
    state.root = vim.fs.dirname(state.root)
    state.expanded[state.root] = true
    render(state.root)
    return
  end
  if node.is_dir and state.expanded[node.path] then
    state.expanded[node.path] = nil
    render(node.path)
    return
  end
  local parent = vim.fs.dirname(node.path)
  if parent ~= state.root and state.expanded[parent] then
    state.expanded[parent] = nil
  end
  render(parent)
end

local function set_root_up()
  state.root = vim.fs.dirname(state.root)
  render(state.root)
end

local function enter_dir()
  local node = current_node()
  if node and node.is_dir and not node.is_root then
    state.root = node.path
    render(state.root)
  end
end

local function create_entry()
  local dir = current_dir()
  local name = vim.fn.input("new: ")
  if name == "" then
    return
  end
  local path = vim.fs.joinpath(dir, name)
  if vim.endswith(name, "/") then
    vim.fn.mkdir(path, "p")
  else
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    local f = io.open(path, "a")
    if f then
      f:close()
    end
  end
  state.expanded[dir] = true
  render(path:gsub("/+$", ""))
end

local function rename_entry()
  local node = current_node()
  if not node or node.is_root then
    return
  end
  local next_name = vim.fn.input("rename: ", node.name)
  if next_name == "" or next_name == node.name then
    return
  end
  local target = vim.fs.joinpath(vim.fs.dirname(node.path), next_name)
  local ok, err = vim.uv.fs_rename(node.path, target)
  if not ok then
    vim.notify(tostring(err), vim.log.levels.ERROR)
    return
  end
  render(target)
end

local function delete_entry()
  local node = current_node()
  if not node or node.is_root then
    return
  end
  local choice = vim.fn.confirm("delete " .. node.name .. "?", "&yes\n&no", 2)
  if choice ~= 1 then
    return
  end
  vim.fs.rm(node.path, { recursive = true, force = true })
  render()
end

local function toggle_hidden()
  state.show_hidden = not state.show_hidden
  render()
end

local function grep_here()
  local dir = current_dir()
  require("ui.grep").open({ cwd = dir, hidden = state.show_hidden })
end

local function map_keys(buf)
  local function map(lhs, fn)
    vim.keymap.set("n", lhs, fn, { buffer = buf, nowait = true, silent = true })
  end
  map("<CR>", activate)
  map("l", activate)
  map("o", activate)
  map("h", collapse_or_up)
  map("-", set_root_up)
  map("cd", enter_dir)
  map("a", create_entry)
  map("r", rename_entry)
  map("d", delete_entry)
  map("H", toggle_hidden)
  map("R", function() render() end)
  map("/", grep_here)
  map("g", grep_here)
  map("q", M.close)
end

function M.close()
  if is_open() then
    vim.api.nvim_win_close(state.win, true)
  end
  state.win = nil
end

function M.open(dir)
  set_highlights()
  if dir then
    state.root = vim.fs.normalize(dir)
  end
  if is_open() then
    vim.api.nvim_set_current_win(state.win)
    render()
    return
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "explorer"

  vim.cmd("topleft vertical " .. state.width .. "split")
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].wrap = false
  vim.wo[win].winfixwidth = true
  vim.wo[win].cursorline = true
  vim.wo[win].list = false
  vim.wo[win].statuscolumn = ""

  state.buf = buf
  state.win = win
  map_keys(buf)
  render()
end

function M.toggle(dir)
  if is_open() then
    M.close()
  else
    M.open(dir)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("roxx_explorer", { clear = true }),
  callback = set_highlights,
})

return M
