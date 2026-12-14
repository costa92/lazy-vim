-- 由 scripts/deps.sh 在 headless nvim 里调用，处理 nvim 内部自动安装的两类东西：
-- Mason 包与 Treesitter 解析器。清单来自 lua/configs/tools.lua。
--   NVIM_DEPS_MODE=check    只报告缺什么
--   NVIM_DEPS_MODE=install  等配置自带的自动安装跑完（安装动作由插件配置触发，这里不重复发起）
local install = vim.env.NVIM_DEPS_MODE == "install"
local tools = require("configs.tools")
local TIMEOUT_MS = 10 * 60 * 1000

-- 加载 mason-lspconfig 会连带加载 mason.nvim，并触发两者各自的 ensure_installed
require("lazy").load({ plugins = { "mason-lspconfig.nvim" } })
local registry = require("mason-registry")

if install then
  local refreshed = false
  registry.refresh(function()
    refreshed = true
  end)
  vim.wait(60 * 1000, function()
    return refreshed
  end)
end

local function mason_packages()
  local to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package
  local names = vim.deepcopy(tools.mason_tools)
  for _, server in ipairs(tools.lsp_servers) do
    names[#names + 1] = to_package[server] or server
  end
  return names
end

local function missing_mason()
  return vim.tbl_filter(function(name)
    return not registry.is_installed(name)
  end, mason_packages())
end

local function mason_busy()
  for _, name in ipairs(missing_mason()) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and pkg:is_installing() then
      return true
    end
  end
  return false
end

local function missing_parsers()
  local installed = {}
  for _, lang in ipairs(require("nvim-treesitter.config").get_installed()) do
    installed[lang] = true
  end
  return vim.tbl_filter(function(lang)
    return not installed[lang]
  end, tools.treesitter_parsers)
end

if install then
  local start = vim.uv.now()
  vim.wait(TIMEOUT_MS, function()
    -- 前 20 秒留给安装任务排队；之后没有任务在跑就不再干等（说明有包装失败了）
    return #missing_mason() == 0 or (vim.uv.now() - start > 20 * 1000 and not mason_busy())
  end, 500)
  if vim.fn.executable("tree-sitter") == 1 then
    vim.wait(TIMEOUT_MS, function()
      return #missing_parsers() == 0
    end, 500)
  end
end

local groups = {
  { "Mason 包", mason_packages(), missing_mason() },
  { "Treesitter 解析器", tools.treesitter_parsers, missing_parsers() },
}
local failed = false
for _, g in ipairs(groups) do
  local label, all, missing = g[1], g[2], g[3]
  if #missing == 0 then
    io.stdout:write(("  [ok]   %s：%d 个全部就绪\n"):format(label, #all))
  else
    failed = true
    io.stdout:write(("  [缺失] %s：%s\n"):format(label, table.concat(missing, ", ")))
  end
end
vim.cmd(failed and "cquit 1" or "qa!")
