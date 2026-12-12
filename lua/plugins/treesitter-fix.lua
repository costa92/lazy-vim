-- nvim-treesitter `main` 分支：模块化 API 已被移除。
-- highlight / indent / fold 改成 nvim 内建 API + FileType autocmd 触发。
-- 解析器通过 `require('nvim-treesitter').install{...}` 异步安装，
-- 不再有 `ensure_installed`。`incremental_selection` 在 main 分支没有
-- 对应模块（旧 <C-space> 快捷键失效，需要的话用 mini.ai 之类替代）。
local parsers = {
  "go", "gomod", "lua", "yaml", "json", "toml",
  "markdown", "markdown_inline", "html", "css", "scss",
  "javascript", "typescript", "tsx", "vue",
  "bash", "vim", "vimdoc", "query",
}

-- 大文件保护阈值：超过 500KB 跳过 Treesitter 高亮/缩进/折叠
local MAX_TS_FILESIZE = 500 * 1024

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup()
    if vim.fn.executable("tree-sitter") == 1 then
      -- 仅在存在缺失解析器时才异步安装，避免每次启动都触发 install()
      local missing = {}
      for _, lang in ipairs(parsers) do
        if #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 then
          missing[#missing + 1] = lang
        end
      end
      if #missing > 0 then
        require("nvim-treesitter").install(missing)
      end
    end

    local filetypes = {
      "go", "gomod", "lua", "yaml", "json", "jsonc", "toml",
      "markdown", "html", "css", "scss",
      "javascript", "javascriptreact", "typescript", "typescriptreact", "vue",
      "bash", "sh", "vim", "help", "query",
    }
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("UserTreesitterSetup", { clear = true }),
      pattern = filetypes,
      callback = function(ev)
        local name = vim.api.nvim_buf_get_name(ev.buf)
        if name ~= "" then
          local stat = (vim.uv or vim.loop).fs_stat(name)
          if stat and stat.size > MAX_TS_FILESIZE then
            -- Neovim 0.12 内置 ftplugin（lua/md/vim 等）会自动调用 vim.treesitter.start()，
            -- 这里显式 stop（含 schedule 兜底）确保大文件真正关闭 Treesitter 高亮
            pcall(vim.treesitter.stop, ev.buf)
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(ev.buf) then
                pcall(vim.treesitter.stop, ev.buf)
              end
            end)
            return
          end
        end

        if not pcall(vim.treesitter.start, ev.buf) then
          return
        end

        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        -- 折叠：原生 treesitter foldexpr，仅对显示当前 buffer 的窗口启用
        for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
          vim.wo[win][0].foldmethod = "expr"
          vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end
      end,
    })
  end,
}
