local M = {}

vim.g.tex_auto_compile = true

local compiling = {}
local viewers = {}

local function pdf_path(file)
  return vim.fn.fnamemodify(file, ":r") .. ".pdf"
end

function M.view(file, line)
  file = file or vim.api.nvim_buf_get_name(0)
  if file == "" then
    return
  end
  local pdf = pdf_path(file)
  if vim.fn.filereadable(pdf) ~= 1 then
    vim.notify("PDF not found: " .. vim.fs.basename(pdf), vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("zathura") ~= 1 then
    vim.notify("zathura not found", vim.log.levels.ERROR)
    return
  end
  if viewers[pdf] then
    return
  end
  line = line or vim.api.nvim_win_get_cursor(0)[1]
  local cmd = {
    "zathura",
    "--synctex-forward",
    string.format("%d:1:%s", line, file),
    pdf,
  }
  local ok, proc = pcall(vim.system, cmd, { detach = true }, function()
    vim.schedule(function()
      viewers[pdf] = nil
    end)
  end)
  if ok then
    viewers[pdf] = proc
  end
end

function M.compile(file, open_viewer)
  file = file or vim.api.nvim_buf_get_name(0)
  if file == "" or vim.fn.fnamemodify(file, ":e") ~= "tex" then
    return
  end
  if vim.fn.executable("latexmk") == 1 and vim.fn.exists(":VimtexCompileSS") == 2 then
    vim.cmd("silent! VimtexCompileSS")
    if open_viewer then
      M.view(file)
    end
    return
  end
  if compiling[file] then
    return
  end
  local engine = vim.fn.executable("pdflatex") == 1 and "pdflatex"
    or vim.fn.executable("xelatex") == 1 and "xelatex"
    or vim.fn.executable("lualatex") == 1 and "lualatex"
    or nil
  if not engine then
    vim.notify("No TeX compiler found", vim.log.levels.ERROR)
    return
  end
  compiling[file] = true
  local dir = vim.fs.dirname(file)
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local cmd = {
    engine,
    "-synctex=1",
    "-interaction=nonstopmode",
    "-file-line-error",
    "-output-directory=" .. dir,
    file,
  }
  vim.system(cmd, { cwd = dir, text = true }, function(res)
    vim.schedule(function()
      compiling[file] = nil
      if res.code == 0 then
        if open_viewer then
          M.view(file, line)
        end
      else
        vim.notify("TeX compile failed (" .. engine .. ")", vim.log.levels.ERROR)
      end
    end)
  end)
end

function M.toggle_auto()
  vim.g.tex_auto_compile = not vim.g.tex_auto_compile
  vim.notify("tex auto-compile: " .. (vim.g.tex_auto_compile and "on" or "off"), vim.log.levels.INFO)
end

function M.setup()
  vim.g.vimtex_view_method = "zathura"
  vim.g.vimtex_quickfix_mode = 0
  vim.g.vimtex_quickfix_open_on_warning = 0
  vim.g.vimtex_compiler_method = vim.fn.executable("latexmk") == 1 and "latexmk" or "generic"
  vim.g.vimtex_compiler_latexmk = {
    options = {
      "-pdf",
      "-verbose",
      "-file-line-error",
      "-synctex=1",
      "-interaction=nonstopmode",
    },
  }

  local group = vim.api.nvim_create_augroup("roxx_tex", { clear = true })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = "*.tex",
    callback = function(args)
      if vim.g.tex_auto_compile then
        M.compile(args.file, true)
      end
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "tex", "plaintex" },
    callback = function(args)
      local function map(lhs, fn)
        vim.keymap.set("n", lhs, fn, { buffer = args.buf, silent = true })
      end
      map("<leader>xc", function()
        M.compile(vim.api.nvim_buf_get_name(args.buf), true)
      end)
      map("<leader>xv", function()
        M.view(vim.api.nvim_buf_get_name(args.buf))
      end)
      map("<leader>xa", M.toggle_auto)
    end,
  })
end

return M
