local M = {}

local rm = nil

function M.setup()
  local ok_ts, ts = pcall(require, "nvim-treesitter")
  if ok_ts and ts.install then
    pcall(ts.setup, {})
  end

  local ok, mod = pcall(require, "render-markdown")
  if ok then
    rm = mod
    rm.setup({})
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("roxx_markdown", { clear = true }),
    pattern = { "markdown", "markdown.mdx" },
    callback = function(args)
      vim.keymap.set("n", "<leader>mr", M.toggle, { buffer = args.buf, silent = true })
    end,
  })
end

function M.toggle()
  if rm and rm.toggle then
    rm.toggle()
    return
  end
  if vim.fn.exists(":RenderMarkdown") == 2 then
    vim.cmd("RenderMarkdown toggle")
    return
  end
  vim.notify("render-markdown not installed", vim.log.levels.WARN)
end

return M
