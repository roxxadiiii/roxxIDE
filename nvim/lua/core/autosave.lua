local M = {}

local delay_ms = 10000
local timers = {}

vim.g.autosave_enabled = true

local function stop_timer(buf)
  local t = timers[buf]
  if t then
    t:stop()
    t:close()
    timers[buf] = nil
  end
end

local function can_save(buf)
  return vim.g.autosave_enabled
    and vim.api.nvim_buf_is_valid(buf)
    and vim.bo[buf].modified
    and vim.bo[buf].modifiable
    and not vim.bo[buf].readonly
    and vim.bo[buf].buftype == ""
    and vim.api.nvim_buf_get_name(buf) ~= ""
end

local function schedule(buf)
  if not can_save(buf) then
    return
  end
  stop_timer(buf)
  local t = vim.uv.new_timer()
  timers[buf] = t
  t:start(delay_ms, 0, function()
    vim.schedule(function()
      stop_timer(buf)
      if can_save(buf) then
        vim.api.nvim_buf_call(buf, function()
          vim.cmd("silent! update")
        end)
      end
    end)
  end)
end

function M.toggle()
  vim.g.autosave_enabled = not vim.g.autosave_enabled
  if not vim.g.autosave_enabled then
    for buf in pairs(timers) do
      stop_timer(buf)
    end
  end
  vim.notify("autosave: " .. (vim.g.autosave_enabled and "on" or "off"), vim.log.levels.INFO)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("roxx_autosave", { clear = true })

  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "InsertLeave" }, {
    group = group,
    callback = function(args)
      schedule(args.buf)
    end,
  })

  vim.api.nvim_create_autocmd({ "BufWritePost", "BufWipeout", "BufDelete" }, {
    group = group,
    callback = function(args)
      stop_timer(args.buf)
    end,
  })
end

return M
