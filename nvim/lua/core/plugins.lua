local M = {}

local specs = {}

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
