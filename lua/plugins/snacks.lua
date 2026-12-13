-- 只启用 image 模块：在 kitty 里把 markdown 的 mermaid 块经 mmdc 渲染成图贴在块下方。
-- 依赖外部命令 mmdc（npm i -g @mermaid-js/mermaid-cli）与 magick。
return {
  "folke/snacks.nvim",
  -- 有意 eager：image 在 BufReadPre 时 setup，bigfile/quickfile 也建议 priority = 1000
  priority = 1000,
  lazy = false,
  init = function()
    -- puppeteer 自带的 chrome-headless-shell 下载不下来，改用系统已安装的 Chromium 系浏览器
    if not vim.env.PUPPETEER_EXECUTABLE_PATH then
      local candidates = {
        "google-chrome",
        "chromium",
        "chromium-browser",
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        vim.fn.expand("~/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"),
        "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
        "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
        "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
      }
      for _, bin in ipairs(candidates) do
        if vim.fn.executable(bin) == 1 then
          vim.env.PUPPETEER_EXECUTABLE_PATH = vim.fn.exepath(bin)
          break
        end
      end
    end
  end,
  opts = {
    -- 与 treesitter-fix.lua 的 500KB 阈值对齐，避免 500KB~1.5MB 生成文件/大 JSON 仍触发 LSP
    bigfile = { enabled = true, size = 500 * 1024 },
    quickfile = { enabled = true },
    image = { enabled = true },
  },
}
