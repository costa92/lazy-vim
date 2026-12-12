-- plugins/lsp.lua - 主 LSP 配置文件（按 FileType 按需注册对应服务器）
local ft_to_servers = {
  go = { "gopls" },
  gomod = { "gopls" },
  gowork = { "gopls" },
  gotmpl = { "gopls" },
  javascript = { "vtsls" },
  javascriptreact = { "vtsls" },
  typescript = { "vtsls" },
  typescriptreact = { "vtsls" },
  vue = { "vtsls", "vue_ls" },
  lua = { "lua_ls" },
  yaml = { "yamlls" },
  ["yaml.docker-compose"] = { "yamlls" },
  ["yaml.gitlab"] = { "yamlls" },
  html = { "html" },
  templ = { "html" },
  css = { "cssls" },
  scss = { "cssls" },
  less = { "cssls" },
  json = { "jsonls" },
  jsonc = { "jsonls" },
  toml = { "taplo" },
  sh = { "bashls" },
  bash = { "bashls" },
  zsh = { "bashls" },
  markdown = { "marksman" },
  ["markdown.mdx"] = { "marksman" },
}

local supported_filetypes = vim.tbl_keys(ft_to_servers)

return {
  "neovim/nvim-lspconfig",
  ft = supported_filetypes,
  dependencies = {
    "hrsh7th/cmp-nvim-lsp", -- 提供完整补全 capabilities（resolveSupport / additionalTextEdits 等）
    "b0o/schemastore.nvim", -- JSON schemas（由 lsp/jsonls.lua 的 before_init 按需加载）
  },
  init = function()
    -- 直接把 mason/bin 前插到 PATH（<0.05ms），无需在打开首个文件时同步加载 mason.nvim 和 mason-lspconfig.nvim
    local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
    if not (vim.env.PATH or ""):find(mason_bin, 1, true) then
      vim.env.PATH = mason_bin .. ":" .. (vim.env.PATH or "")
    end
  end,
  config = function()
    local lsp_common = require("lsp")
    lsp_common.setup_global()

    local configured = {}
    local function ensure_server(server)
      if configured[server] then
        return
      end
      configured[server] = true

      local ok, config = pcall(require, "lsp." .. server)
      if not ok then
        -- 只有"文件不存在"才回退到默认配置；配置文件自身的语法/运行错误必须抛出
        if not tostring(config):match("module 'lsp%.[%w_]+' not found") then
          error(config)
        end
        config = nil
      end
      lsp_common.setup_server(server, config)
    end

    local function ensure_for_ft(ft)
      local servers = ft_to_servers[ft]
      if not servers then
        return
      end
      for _, server in ipairs(servers) do
        ensure_server(server)
      end
    end

    -- 为当前已打开的 buffer 立即注册对应 LSP
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) then
        ensure_for_ft(vim.bo[buf].filetype)
      end
    end

    -- 后续打开其他语言文件时按需注册对应 LSP
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("LazyLspServerRegister", { clear = true }),
      pattern = supported_filetypes,
      callback = function(ev)
        ensure_for_ft(vim.bo[ev.buf].filetype)
      end,
    })
  end,
}
