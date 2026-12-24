local M = {}

local delay_ms = 500
local timers = {}
local suppress = {}
local conform = nil

vim.g.format_on_save = true

local prettier_fts = {
  javascript = { "prettier" },
  javascriptreact = { "prettier" },
  typescript = { "prettier" },
  typescriptreact = { "prettier" },
  json = { "prettier" },
  jsonc = { "prettier" },
  yaml = { "prettier" },
  yml = { "prettier" },
  markdown = { "prettier" },
  html = { "prettier" },
  css = { "prettier" },
  scss = { "prettier" },
  less = { "prettier" },
  graphql = { "prettier" },
}

local function stop_timer(buf)
  local t = timers[buf]
  if t then
    t:stop()
    t:close()
    timers[buf] = nil
  end
end

local function can_format(buf)
  return vim.api.nvim_buf_is_valid(buf)
    and vim.bo[buf].modifiable
    and not vim.bo[buf].readonly
    and vim.bo[buf].buftype == ""
    and vim.api.nvim_buf_get_name(buf) ~= ""
end

function M.format(buf, save_after)
  buf = buf or vim.api.nvim_get_current_buf()
  if not can_format(buf) then
    return
  end
  local before_tick = vim.b[buf].changedtick
  local function on_done()
    if not save_after or not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    if vim.bo[buf].modified and vim.b[buf].changedtick ~= before_tick then
      suppress[buf] = true
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! update")
      end)
      suppress[buf] = nil
    end
  end
  if conform then
    conform.format({
      bufnr = buf,
      async = true,
      timeout_ms = 3000,
      lsp_format = "fallback",
    }, on_done)
  else
    vim.lsp.buf.format({ bufnr = buf, async = true })
  end
end

local function schedule(buf)
  if not vim.g.format_on_save or not can_format(buf) then
    return
  end
  stop_timer(buf)
  local t = vim.uv.new_timer()
  timers[buf] = t
  t:start(delay_ms, 0, function()
    vim.schedule(function()
      stop_timer(buf)
      if vim.g.format_on_save and can_format(buf) and not vim.bo[buf].modified then
        M.format(buf, true)
      end
    end)
  end)
end

function M.toggle()
  vim.g.format_on_save = not vim.g.format_on_save
  if not vim.g.format_on_save then
    for buf in pairs(timers) do
      stop_timer(buf)
    end
  end
  vim.notify("format on save: " .. (vim.g.format_on_save and "on" or "off"), vim.log.levels.INFO)
end

function M.setup()
  local ok, mod = pcall(require, "conform")
  if ok then
    conform = mod
    conform.setup({
      formatters_by_ft = prettier_fts,
      default_format_opts = {
        lsp_format = "fallback",
      },
      notify_on_error = false,
      notify_no_formatters = false,
    })
  end

  vim.api.nvim_create_user_command("FormatInstall", function()
    vim.cmd("MasonInstall prettier")
  end, {})

  local group = vim.api.nvim_create_augroup("roxx_format", { clear = true })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(args)
      if suppress[args.buf] then
        suppress[args.buf] = nil
        return
      end
      schedule(args.buf)
    end,
  })

  vim.api.nvim_create_autocmd({ "BufWipeout", "BufDelete" }, {
    group = group,
    callback = function(args)
      stop_timer(args.buf)
      suppress[args.buf] = nil
    end,
  })
end

return M
