local M = {}
local cmd = "opencode . --auto"
local panel = { win = { position = "right", width = 0.21 } }

function M.toggle()
  Snacks.terminal.toggle(cmd, panel)
end

function M.show()
  local term = Snacks.terminal.get(cmd, panel)
  term:show():focus()
  vim.cmd.startinsert()
  return term
end

-- Without --port, OpenCode accepts input via its TUI rather than HTTP.
-- Wait for the first frame on startup and paste a draft, never a Return key.
local function draft(text)
  local term = M.show()
  local function paste(tries)
    if not term:buf_valid() then return end
    local lines = vim.api.nvim_buf_get_lines(term.buf, 0, -1, false)
    if table.concat(lines):find("%S") then
      local clean = text:gsub("%c", " ")
      vim.api.nvim_chan_send(vim.b[term.buf].terminal_job_id, "\027[200~" .. clean .. "\027[201~")
    elseif tries > 0 then
      vim.defer_fn(function() paste(tries - 1) end, 100)
    else
      vim.notify("OpenCode is still starting. Retry the shortcut when chat is ready.", vim.log.levels.WARN)
    end
  end
  paste(150)
end

function M.ask(choose)
  local ref = ""
  if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
    local line, other = vim.fn.line("."), vim.fn.line(".")
    if vim.fn.mode():match("^[vV\22]") then
      other = vim.fn.line("v")
      vim.cmd.normal({ "\027", bang = true })
    end
    ref = require("opencode").format({
      path = vim.api.nvim_buf_get_name(0), rel = vim.fn.getcwd(),
      from = { math.min(line, other) }, to = line ~= other and { math.max(line, other) } or nil,
    }) .. " "
  end
  if not choose then
    if ref == "" then M.show() else draft(ref) end
    return
  end
  vim.ui.select({
    "Explain this code in simple terms", "Fix the issue", "Review for bugs",
    "Write tests", "Add documentation", "Implement this", "Suggest optimizations",
  }, { prompt = "OpenCode: prepare a draft" }, function(action)
    if action then vim.schedule(function() draft(ref .. action .. " ") end) end
  end)
end

return M
