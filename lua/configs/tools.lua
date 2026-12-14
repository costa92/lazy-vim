-- nvim 内部自动安装的工具清单（单一来源）：
-- plugins/mason.lua、plugins/treesitter-fix.lua 与 scripts/nvim-deps.lua 都读这里。
return {
  -- Mason 包名（不是 lspconfig 服务器名），供 conform.nvim 调用
  mason_tools = {
    "gofumpt",   -- Go formatter
    "shfmt",     -- Shell formatter
    "prettier",  -- JSON/YAML/Markdown/JS/TS formatter
    "prettierd", -- Prettier daemon (faster)
    "stylua",    -- Lua formatter
  },

  -- lspconfig 服务器名，由 mason-lspconfig 映射成 Mason 包名后安装
  lsp_servers = {
    "gopls",    -- Go
    "lua_ls",   -- Lua
    "bashls",   -- Bash
    "jsonls",   -- JSON
    "marksman", -- Markdown
    "yamlls",   -- YAML
    "taplo",    -- TOML
    "vtsls",    -- TypeScript/JavaScript（取代 ts_ls，两者不可共存）
    "vue_ls",   -- Vue SFC（依赖 vtsls 提供 <script> 的 TS 能力）
    "html",     -- HTML
    "cssls",    -- CSS
  },

  treesitter_parsers = {
    "go", "gomod", "lua", "yaml", "json", "toml",
    "markdown", "markdown_inline", "html", "css", "scss",
    "javascript", "typescript", "tsx", "vue",
    "bash", "vim", "vimdoc", "query",
  },
}
