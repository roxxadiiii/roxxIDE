local M = {}

local specs = {
  { src = "https://github.com/Mofiqul/dracula.nvim", name = "dracula.nvim" },
  { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight.nvim" },
  { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
  { src = "https://github.com/decaycs/decay.nvim", name = "decay" },
  { src = "https://github.com/nvim-tree/nvim-web-devicons", name = "nvim-web-devicons" },
  { src = "https://github.com/mason-org/mason.nvim", name = "mason.nvim" },
  { src = "https://github.com/rachartier/tiny-inline-diagnostic.nvim", name = "tiny-inline-diagnostic.nvim" },
  { src = "https://github.com/stevearc/conform.nvim", name = "conform.nvim" },
  { src = "https://github.com/lervag/vimtex", name = "vimtex" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" },
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim", name = "render-markdown.nvim" },
}

if #specs > 0 then
  vim.pack.add(specs)
end

function M.update()
  vim.pack.update()
end

function M.clean()
  local unused = {}
  for _, plug in ipairs(vim.pack.get()) do
    if not plug.active then
      unused[#unused + 1] = plug.spec.name
    end
  end
  if #unused == 0 then
    vim.notify("No unused plugins", vim.log.levels.INFO)
    return
  end
  vim.pack.del(unused)
end

return M
