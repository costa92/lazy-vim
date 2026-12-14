return {
  "mfussenegger/nvim-lint",
  event = { "BufWritePre", "BufWritePost" },
  cmd = "Lint",
  config = function()
    local lint = require("lint")

    -- 配置不同语言的 linter
    lint.linters_by_ft = {
      -- Go 语言检测（使用系统安装的 golangci-lint）
      go = { "golangcilint" },

      -- 明确禁用 Dockerfile 检测
      dockerfile = {},
    }

    -- golangcilint 直接使用 nvim-lint 内置实现（已自动适配 golangci-lint v1/v2 参数与空输出容错）

    -- 自动触发 lint - 优化频率
    local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

    -- 减少触发频率，只在关键时刻运行
    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      group = lint_augroup,
      callback = function()
        -- 只对支持的文件类型运行 lint
        local ft = vim.bo.filetype
        if lint.linters_by_ft[ft] and next(lint.linters_by_ft[ft]) then
          lint.try_lint()
        end
      end,
    })

    -- 手动触发 lint 的命令
    vim.api.nvim_create_user_command("Lint", function()
      lint.try_lint()
    end, { desc = "Run linter on current buffer" })

  end,
}