return {
  "ray-x/go.nvim",
  dependencies = {  -- 依赖项修正
    "ray-x/guihua.lua",
    "neovim/nvim-lspconfig",
    "nvim-treesitter/nvim-treesitter",
  },
  ft = { "go", "gomod" },
  keys = {
    { "<leader>fe", "<cmd>GoIfErr<CR>", ft = "go", desc = "[Go] Insert if err != nil" },
    { "<leader>gf", "<cmd>GoFillStruct<CR>", ft = "go", desc = "[Go] Fill Struct" },
    { "<leader>fc", "<cmd>GoFillSwitch<CR>", ft = "go", desc = "[Go] Fill Switch" },
    { "<leader>ta", "<cmd>GoAddTag<CR>", ft = "go", desc = "[Go] Add Struct Tag" },
    { "<leader>tr", "<cmd>GoRmTag<CR>", ft = "go", desc = "[Go] Remove Struct Tag" },
    { "<leader>tc", "<cmd>GoClearTag<CR>", ft = "go", desc = "[Go] Clear Struct Tag" },
  },
  -- 不要用 update_all_sync()：会在前台串行执行 20+ 个 `go install ...@latest`，直接把 Neovim 界面卡死数分钟。
  -- 如需安装/更新 Go 辅助工具，在 Neovim 内手动执行 :GoInstallBinaries 或 :GoUpdateBinaries 即可。
  build = function()
    require("go.install").update_all()
  end,
  config = function()
    require("go").setup({
      verbose = false,
      -- 禁用 go.nvim 接管全局诊断，避免覆盖 lua/plugins/diagnostics.lua 的图标和 virtual_text 配置
      diagnostic = false,
      dap_debug = false,
      -- 禁用 go.nvim 的自动格式化，使用 gopls 统一格式化
      lsp_cfg = false,  -- 不让 go.nvim 管理 LSP 配置
      lsp_gofumpt = false,  -- 禁用 go.nvim 的格式化
      lsp_on_attach = false,  -- 不使用 go.nvim 的 on_attach
      -- go.nvim 的 codelens 在 InsertLeave 调用 vim.lsp.codelens.enable()，
      -- 但该 API 在 Neovim 0.12-dev 里不存在（只有 .refresh），会报
      -- "attempt to call field 'enable' (a nil value)"。关掉即可。
      lsp_codelens = false,
    })

    -- 注释掉 go.nvim 的自动格式化，使用 lsp.lua 中的 gopls 格式化
    -- require("go.format").goimports()  -- goimports + gofmt

    -- 自动格式化配置已移至 lsp.lua，由 gopls 统一处理
    -- local format_sync_grp = vim.api.nvim_create_augroup("GoFormat", {})
    -- vim.api.nvim_create_autocmd("BufWritePre", {
    --   pattern = "*.go",
    --   group = format_sync_grp,
    --   callback = function()
    --     require("go.format").goimports()  -- goimports + gofmt
    --   end,
    -- })
  end
}
