return {
  { "AlexvZyl/nordic.nvim", priority = 1000 },
  { "LazyVim/LazyVim", opts = { colorscheme = "nordic" } },
  {
    "nickjvandyke/opencode.nvim",
    version = "*", -- OpenCode 1.x
    lazy = false,
    init = function()
      local chat = require("config.chat")
      vim.g.opencode_opts = { server = { start = chat.show } }
      vim.api.nvim_create_user_command("OpenCodeChat", chat.toggle, {})
    end,
  },
}
