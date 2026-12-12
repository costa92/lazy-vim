-- .env 文件类型支持配置（纯 autocmd，不再包裹在重复的 nvim-lspconfig spec 里，避免覆盖 plugins/lsp.lua）
local dotenv_group = vim.api.nvim_create_augroup("DotenvSupport", { clear = true })

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = dotenv_group,
  pattern = {
    ".env",
    ".env.*",
    "*.env",
    ".envrc",
    ".env.local",
    ".env.development",
    ".env.production",
    ".env.test",
  },
  callback = function(ev)
    -- 使用独立 filetype 避免触发 bashls / shfmt 误报与误格式化，同时复用 bash 语法高亮
    vim.bo[ev.buf].filetype = "dotenv"
    pcall(vim.treesitter.language.register, "bash", "dotenv")
    if not pcall(vim.treesitter.start, ev.buf, "bash") then
      vim.bo[ev.buf].syntax = "sh"
    end

    -- 设置 .env 文件特定的选项
    vim.bo[ev.buf].commentstring = "# %s"

    -- 设置特定的缩进选项
    vim.bo[ev.buf].tabstop = 2
    vim.bo[ev.buf].shiftwidth = 2
    vim.bo[ev.buf].expandtab = true
  end,
  desc = "设置 .env 文件类型和选项",
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = dotenv_group,
  pattern = { ".env*", "*.env" },
  callback = function()
    -- 移除行尾空白，同时保留光标位置且不污染搜索寄存器
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns silent! %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
  desc = "清理 .env 文件的行尾空白",
})

return {}