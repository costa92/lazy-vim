-- vim.g.screenkey_statusline_component = true
return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  opts = {
    extensions = { "lazy", "mason", "nvim-dap-ui", "quickfix" },
    sections = {
      lualine_c = {
        { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
        -- path = 1 显示相对项目根的路径；改为 3 显示绝对路径（带 ~）
        { "filename", path = 1, shorting_target = 40 },
      },
      lualine_x = { "encoding", "fileformat", "filetype" },
      lualine_y = {
        { "progress", separator = " ", padding = { left = 1, right = 0 } },
        { "location", padding = { left = 0, right = 1 } },
      },
      lualine_z = {
        function()
          return " " .. os.date("%R")
        end,
      },
    },
  },
}
