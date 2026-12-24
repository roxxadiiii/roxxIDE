local M = {}

local servers = {
  pyright = {
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = {
      "pyproject.toml",
      "setup.py",
      "setup.cfg",
      "requirements.txt",
      "pyrightconfig.json",
      ".git",
    },
    settings = {
      python = {
        analysis = {
          autoSearchPaths = true,
          useLibraryCodeForTypes = true,
          diagnosticMode = "openFilesOnly",
        },
      },
    },
  },
  texlab = {
    cmd = { "texlab" },
    filetypes = { "tex", "plaintex", "bib" },
    root_markers = {
      ".latexmkrc",
      ".texlabroot",
      "texlabroot",
      "Tectonic.toml",
      ".git",
    },
    settings = {
      texlab = {
        build = {
          onSave = false,
        },
      },
    },
  },
  marksman = {
    cmd = { "marksman", "server" },
    filetypes = { "markdown", "markdown.mdx" },
    root_markers = { ".marksman.toml", ".git" },
  },
  bashls = {
    cmd = { "bash-language-server", "start" },
    filetypes = { "bash", "sh" },
    root_markers = { ".git" },
    settings = {
      bashIde = {
        globPattern = "*@(.sh|.inc|.bash|.command)",
      },
    },
  },
  cssls = {
    cmd = { "vscode-css-language-server", "--stdio" },
    filetypes = { "css", "scss", "less" },
    root_markers = { "package.json", ".git" },
    settings = {
      css = { validate = true },
      scss = { validate = true },
      less = { validate = true },
    },
  },
  lua_ls = {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = {
      ".luarc.json",
      ".luarc.jsonc",
      ".stylua.toml",
      "stylua.toml",
      ".git",
    },
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
        completion = { callSnippet = "Replace" },
        telemetry = { enable = false },
      },
    },
  },
}

local mason_packages = {
  "pyright",
  "texlab",
  "marksman",
  "bash-language-server",
  "lua-language-server",
  "css-lsp",
  "prettier",
}

local function setup_mason()
  local ok, mason = pcall(require, "mason")
  if not ok then
    return
  end
  mason.setup({
    ui = {
      border = "rounded",
    },
  })
  vim.api.nvim_create_user_command("LspInstall", function()
    vim.cmd("MasonInstall " .. table.concat(mason_packages, " "))
  end, {})
end

local function on_attach(args)
  local client = vim.lsp.get_client_by_id(args.data.client_id)
  if not client then
    return
  end
  local buf = args.buf
  if client:supports_method("textDocument/completion") then
    vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, { buffer = buf, silent = true })
  end

  if client:supports_method("textDocument/documentColor") then
    vim.keymap.set("n", "<leader>lp", vim.lsp.document_color.color_presentation, { buffer = buf, silent = true })
  end

  local function map(lhs, fn)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true })
  end

  map("gd", vim.lsp.buf.definition)
  map("gD", vim.lsp.buf.declaration)
  map("gr", vim.lsp.buf.references)
  map("gi", vim.lsp.buf.implementation)
  map("K", function()
    vim.lsp.buf.hover({ border = "rounded" })
  end)
  map("<leader>rn", vim.lsp.buf.rename)
  map("<leader>ca", vim.lsp.buf.code_action)
end

function M.setup()
  setup_mason()

  local icons_ok = require("ui.icons").available()
  vim.lsp.document_color.enable(true, nil, {
    style = icons_ok and "virtual" or "■ ",
  })

  local names = {}
  for name, cfg in pairs(servers) do
    vim.lsp.config[name] = cfg
    names[#names + 1] = name
  end
  vim.lsp.enable(names)

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("roxx_lsp", { clear = true }),
    callback = on_attach,
  })
end

return M
