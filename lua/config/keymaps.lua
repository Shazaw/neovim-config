-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set
local function ask()
  require("config.chat").ask(false)
end
local function actions()
  require("config.chat").ask(true)
end
local function files()
  Snacks.picker.files()
end
local modes = { "n", "i", "x", "t" }

map(modes, "<F4>", "<Cmd>OpenCodeChat<CR>", { desc = "Toggle OpenCode chat" })
map({ "n", "x" }, "<leader>aa", ask, { desc = "Ask OpenCode about cursor or selection" })
map({ "n", "x" }, "<leader>as", actions, { desc = "OpenCode actions" })
map({ "n", "i" }, "<C-p>", files, { desc = "Find files" })

local function guide()
  require("config.beginner").open()
end

local function palette()
  local items = {}
  local function add(text, run)
    items[#items + 1] = { text = text, run = run }
  end
  add("Find files                     Ctrl+P", files)
  add("Beginner guide • How do I…?    .", guide)
  add("Search text in project         Space /", function() Snacks.picker.grep() end)
  add("Save file                      Ctrl+S", vim.cmd.write)
  add("OpenCode: Toggle chat          F4", vim.cmd.OpenCodeChat)
  add("OpenCode: Ask about code       Space a a", ask)
  add("OpenCode: Explain, fix, review or test   Space a s", actions)
  add("File explorer                  Space e", function() Snacks.explorer() end)
  add("Switch open files / buffers", function() Snacks.picker.buffers() end)
  add("Search keyboard shortcuts", function() Snacks.picker.keymaps() end)
  add("New empty file", vim.cmd.enew)
  add("Undo last change", vim.cmd.undo)
  add("Redo change", vim.cmd.redo)
  add("Format code", function() LazyVim.format({ force = true }) end)
  add("Open terminal", function() Snacks.terminal() end)
  add("Beginner tutorial", vim.cmd.Tutor)
  add("Quit / exit editor", function() vim.cmd("confirm qall") end)
  for _, name in ipairs(vim.fn.getcompletion("", "command")) do
    add(":" .. name, function() vim.api.nvim_feedkeys(":" .. name, "n", false) end)
  end
  Snacks.picker({
    title = "Commands • . for beginner guide • Enter to choose",
    items = items,
    format = "text",
    layout = { preset = "select" },
    win = { input = { keys = {
      ["."] = { "guide", mode = { "i", "n" } },
      ["<C-.>"] = { "guide", mode = { "i", "n" } },
    } } },
    actions = {
      guide = function(picker)
        -- Only the first dot is a shortcut. Keep dots in search terms literal.
        if vim.api.nvim_get_current_line() ~= "" then
          vim.api.nvim_feedkeys(".", "in", false)
          return
        end
        picker:close()
        vim.schedule(guide)
      end,
    },
    confirm = function(picker, item)
      picker:close()
      if item then vim.schedule(function() item.run() end) end
    end,
  })
end
for _, key in ipairs({ "<C-.>", "<F1>" }) do
  map(modes, key, palette, { desc = "Search commands" })
end
