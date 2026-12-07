-- Word count in the statusline for prose filetypes (text, markdown, org).
-- Shows "N words"; in visual mode shows "selected/total words".
-- Uses the same counting as g<C-g> (wordcount()): runs of non-blank characters.

local prose = { text = true, markdown = true, org = true }

-- cache the whole-buffer count per buffer, keyed on changedtick
local cache = {}

local function count()
  local buf = vim.api.nvim_get_current_buf()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    local wc = vim.fn.wordcount()
    return string.format("%d/%d words", wc.visual_words or 0, wc.words)
  end
  local tick = vim.b[buf].changedtick
  local c = cache[buf]
  if not c or c.tick ~= tick then
    c = { tick = tick, words = vim.fn.wordcount().words }
    cache[buf] = c
  end
  return string.format("%d words", c.words)
end

vim.api.nvim_create_autocmd("BufWipeout", { callback = function(ev) cache[ev.buf] = nil end })

---@type LazySpec
return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local component = {
      condition = function() return prose[vim.bo.filetype] end,
      provider = function() return " " .. count() .. " " end,
      hl = { fg = "fg", bg = "bg" },
    }
    -- default statusline ends with ..., nav, mode: put the count just before nav
    table.insert(opts.statusline, #opts.statusline - 1, component)
  end,
}
