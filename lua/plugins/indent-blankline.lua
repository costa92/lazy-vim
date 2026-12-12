return {
  "lukas-reineke/indent-blankline.nvim",
  main = "ibl",
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "IBLToggle", "IBLEnable", "IBLDisable" },
  keys = {
    { "<leader>il", "<cmd>IBLToggle<CR>", desc = "Toggle indent guides" },
  },
  opts = {
    indent = { char = "│" },
    scope = { show_start = true, show_end = true },
  },
}
