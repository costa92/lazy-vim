-- 尽早启用 Lua 字节码缓存，加速配置与插件加载
if vim.loader then
  vim.loader.enable()
end

require("configs.basic")   -- 加载全局配置
require("configs.lazy")    -- 加载插件管理器
require("configs.keymaps") -- 加载全局快捷键

-- 主题必须在插件管理器加载后应用
vim.o.background = "dark" -- or "light" for light mode
vim.cmd.colorscheme("tokyonight-night") -- 应用主题
-- 诊断默认开启（行内提示样式见 lua/plugins/diagnostics.lua）；<leader>td 可随时开关
-- inlay_hint 默认即关闭，无需在启动时调用 vim.lsp.inlay_hint.enable(false)（会提前加载整个 vim.lsp）
-- vim.cmd.colorscheme("gruvbox") -- 应用主题
