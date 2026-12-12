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
  callback = function()
    -- 设置文件类型为 sh 以获得语法高亮
    vim.bo.filetype = "sh"

    -- 设置 .env 文件特定的选项
    vim.bo.commentstring = "# %s"

    -- 设置特定的缩进选项
    vim.bo.tabstop = 2
    vim.bo.shiftwidth = 2
    vim.bo.expandtab = true
  end,
  desc = "设置 .env 文件类型和选项",
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = dotenv_group,
  pattern = { ".env*", "*.env" },
  callback = function()
    -- 移除行尾空白
    vim.cmd([[silent! %s/\s\+$//e]])
  end,
  desc = "清理 .env 文件的行尾空白",
})

return {}