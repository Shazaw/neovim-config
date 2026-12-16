local formats = {
  "png", "jpg", "jpeg", "jpe", "jfif", "jp2", "gif", "webp", "bmp", "tif", "tiff",
  "heic", "heif", "avif", "ico", "svg", "psd", "tga", "dds", "exr", "pdf",
  "mp4", "mov", "avi", "mkv", "webm",
}
-- BufReadCmd patterns are case-sensitive on Linux (e.g. camera files named .JPG).
for i = 1, #formats do
  table.insert(formats, formats[i]:upper())
end

-- Keep the complete page, including margins and blank pages.
local pdf_args = { "-density", 144, "{src}[{page}]", "-background", "white", "-alpha", "remove" }

local function pdf_keys(ev)
  local buf = ev.buf
  local file = vim.api.nvim_buf_get_name(buf)
  if not file:lower():match("%.pdf$") or vim.fn.executable("pdfinfo") == 0 then return end

  local page, pages = 1, nil
  local function turn(delta)
    if not pages then
      vim.notify("PDF page count unavailable", vim.log.levels.WARN)
      return
    end
    local target = math.max(1, math.min(pages, page + delta * vim.v.count1))
    if target ~= page then
      page = target
      Snacks.image.placement.clean(buf)
      Snacks.image.placement.new(buf, file .. "#page=" .. page, { conceal = true, auto_resize = true })
    end
    vim.notify(("Page %d of %d"):format(page, pages), vim.log.levels.INFO, { title = "PDF" })
  end
  for _, key in ipairs({ "j", "<PageDown>", "<Right>" }) do
    vim.keymap.set("n", key, function() turn(1) end, { buffer = buf, desc = "Next PDF page" })
  end
  for _, key in ipairs({ "k", "<PageUp>", "<Left>" }) do
    vim.keymap.set("n", key, function() turn(-1) end, { buffer = buf, desc = "Previous PDF page" })
  end
  vim.system({ "pdfinfo", file }, { text = true, env = { LC_ALL = "C" } }, function(result)
    pages = tonumber((result.stdout or ""):match("Pages:%s*(%d+)"))
  end)
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        formats = formats,
        convert = {
          notify = true,
          magick = { pdf = pdf_args, PDF = pdf_args },
        },
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("FileType", { pattern = "image", callback = pdf_keys })
    end,
  },
}
