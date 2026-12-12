return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown", "Avante" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },
  config = function()
    require("render-markdown").setup({
      latex = { enabled = false },
      -- 走 Neovim 内置 LSP 补全通道，避免打开 .md 时 render-markdown 去 require("cmp") 误拉起整个 nvim-cmp 补全栈
      completions = { lsp = { enabled = true } },
      -- 默认 'hide' 会整行隐藏 ``` 围栏行，snacks.image 挂在闭合围栏下的 mermaid 图随之不可见
      code = { border = "thin" },
      -- 让 avante.lua 依赖项声明的 Avante filetype 也渲染 markdown
      file_types = { "markdown", "Avante" },
    })

    -- 注意：不要自定义 `:RenderMarkdown` 用户命令。
    -- 新版 render-markdown.nvim 已经自动注册同名命令，支持子命令：
    --   :RenderMarkdown             -- 等价于 enable
    --   :RenderMarkdown toggle      -- 全局切换
    --   :RenderMarkdown buf_toggle  -- 当前 buffer 切换
    --   :RenderMarkdown enable / disable / buf_enable / buf_disable
    --   :RenderMarkdown expand / contract / preview / log / debug / config
    -- 旧的 M.render() 零参数调用已废弃（新签名需要 context 对象），
    -- 再包一层自定义命令只会 shadow 掉插件本身的命令并报
    -- "attempt to index local 'ctx' (a nil value)"。

    -- 为 .md 文件绑定 buffer-local 快捷键：切换当前 buffer 的 md 渲染
    local function bind_md_toggle(buf)
      vim.keymap.set("n", "<leader>md", "<cmd>RenderMarkdown buf_toggle<CR>", {
        buffer = buf,
        desc = "[Markdown] Toggle inline render (current buffer)",
      })
    end

    -- 首个 markdown buffer 打开时 FileType 先于 config() 触发，这里为其立即补绑
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "markdown" then
        bind_md_toggle(buf)
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("RenderMarkdownKeymaps", { clear = true }),
      pattern = "markdown",
      callback = function(ev)
        bind_md_toggle(ev.buf)
      end,
    })
  end,
}
