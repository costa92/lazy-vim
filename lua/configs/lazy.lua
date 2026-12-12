-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- 注意：lazy.nvim 会忽略 import 行上的 event/cmd/ft/keys，
    -- 所有懒加载触发器统一在对应 plugins/*.lua 文件内声明。

    -- 核心插件
    { import = "plugins/tokyonight" },
    { import = "plugins/guess-indent" },

    -- UI 插件
    { import = "plugins/alpha" },
    { import = "plugins/gruvbox" },
    { import = "plugins/lualine" },
    { import = "plugins/bufferline" },
    { import = "plugins/indent-blankline" },
    { import = "plugins/notify" },
    { import = "plugins/which-key" },

    -- 编辑功能
    { import = "plugins/autopairs" },
    { import = "plugins/comment" },
    { import = "plugins/conform" },
    { import = "plugins/surround" },

    -- 代码检测和诊断
    { import = "plugins/nvim-lint" },
    { import = "plugins/diagnostics" },

    -- 文件管理
    { import = "plugins/neo-tree" },
    { import = "plugins/fzf" },
    { import = "plugins/toggleterm" },

    -- LSP 和开发工具
    { import = "plugins/mason" },
    { import = "plugins/lsp" },
    { import = "plugins/cmp" },
    { import = "plugins/treesitter-fix" },
    { import = "plugins/treesitter-textobjects" },
    { import = "plugins/fidget" },

    -- 调试 / 测试
    { import = "plugins/dap" },
    { import = "plugins/neotest" },

    -- 快速文件跳转
    { import = "plugins/harpoon" },

    -- Git 集成
    { import = "plugins/gitsigns" },
    { import = "plugins/blame" },
    { import = "plugins/vim-fugitive" },
    { import = "plugins/lazygit" },

    -- quickfix 增强
    { import = "plugins/bqf" },

    -- 语言特定
    { import = "plugins/go-vim" },
    { import = "plugins/markdown" },
    { import = "plugins/dotenv" },

    -- 高级功能
    { import = "plugins/root" },
    { import = "plugins/visual-multi" },
    { import = "plugins/render-markdown-fix" },
    { import = "plugins/snacks" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "tokyonight" } },
  rocks = { enabled = false }, -- 当前插件不依赖 luarocks，关闭检查避免 checkhealth 报错
  -- automatically check for plugin updates
  checker = {
    enabled = false,    -- 完全禁用更新检查
    notify = false      -- 关闭所有通知
    -- frequency = 604800  -- 检查间隔改为每周一次（单位：秒）
  },

  ui = {
    icons = {
      ft = "",
      lazy = "󰂠 ",
      loaded = "",
      not_loaded = "",
    },
  },

  performance = {
    cache = {
      enabled = true, -- 启用缓存
    },
    reset_packpath = true, -- 重置 packpath
    rtp = {
      reset = true, -- 重置 runtimepath
      -- 增加更多禁用的默认插件以提升性能
      disabled_plugins = {
        "2html_plugin", "tohtml", "getscript", "getscriptPlugin", "gzip",
        "logipat", "netrw", "netrwPlugin", "netrwSettings", "netrwFileHandlers",
        "matchit", "tar", "tarPlugin", "rrhelper", "spellfile_plugin",
        "vimball", "vimballPlugin", "zip", "zipPlugin", "tutor", "rplugin",
        "synmenu", "optwin", "compiler", "bugreport",
        "shada_plugin", "man",
      },
      -- 排除不应作为插件加载的路径
      paths = {
        -- 排除 LSP 子目录，这些是配置模块而不是插件
      },
    },
  },
  -- 配置插件发现规则
  dev = {
    patterns = {},
  },
})
