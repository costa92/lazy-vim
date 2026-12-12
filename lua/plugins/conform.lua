return {
  'stevearc/conform.nvim',
  event = { "BufWritePre" },
  cmd = { "ConformInfo", "Format" },
  keys = {
    {
      "<leader>fm",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "[Format] Format buffer",
    },
  },
  config = function()
    require("conform").setup({
      formatters_by_ft = {
        -- Go（gofumpt 是 gofmt 严格超集，无需再串联 gofmt）
        go = { "goimports", "gofumpt" },

        -- Lua
        lua = { "stylua" },

        -- Python
        python = { "isort", "black" },

        -- Rust
        rust = { "rustfmt", lsp_format = "fallback" },

        -- JavaScript / TypeScript
        javascript = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },

        -- Web 相关
        vue = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        scss = { "prettierd", "prettier", stop_after_first = true },
        less = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        jsonc = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },

        -- Markdown
        markdown = { "prettierd", "prettier", stop_after_first = true },

        -- Shell
        sh = { "shfmt" },
        bash = { "shfmt" },
      },

      -- 异步保存后格式化：不阻塞 :w / <C-s> 写入与输入响应
      format_after_save = {
        lsp_format = "fallback",
      },

      -- 设置格式化器选项
      formatters = {
        prettier = {
          prepend_args = { "--tab-width", "2", "--single-quote" },
        },
        prettierd = {
          prepend_args = { "--tab-width", "2", "--single-quote" },
        },
      },
    })

    -- 添加格式化命令
    vim.api.nvim_create_user_command("Format", function(args)
      local range = nil
      if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1] or ""
        range = {
          start = { args.line1, 0 },
          ["end"] = { args.line2, end_line:len() },
        }
      end
      require("conform").format({ async = true, lsp_format = "fallback", range = range })
    end, { range = true })
  end
}
