-- Org auto bullets: insert-mode <CR> that continues plain lists (used by lua/plugins/orgmode.lua).
-- Mapped as a <Cmd> string, not a Lua callback: blink.cmp wraps <CR> and replays fallbacks in a
-- textlocked context where callbacks cannot edit the buffer.
local M = {}

-- List item with only a bullet (and maybe an empty checkbox) and no text yet.
local function is_empty_item(line)
  return line:match "^%s*[-+]%s*$"
    or line:match "^%s+%*%s*$"
    or line:match "^%s*%d+[.)]%s*$"
    or line:match "^%s*[-+]%s+%[.?%]%s*$"
    or line:match "^%s+%*%s+%[.?%]%s*$"
    or line:match "^%s*%d+[.)]%s+%[.?%]%s*$"
end

-- Line is a plain-list item. A '*' bullet must be indented, otherwise it is a headline.
local function is_list_item(line)
  return line:match "^%s*[-+]%s" or line:match "^%s+%*%s" or line:match "^%s*%d+[.)]%s"
end

function M.cr()
  local org = require "orgmode"
  local line = vim.api.nvim_get_current_line()
  local col = vim.fn.col "."
  local at_eol = vim.trim(line:sub(col)) == ""
  if at_eol and is_list_item(line .. " ") then
    if is_empty_item(line) then
      vim.api.nvim_set_current_line ""
      vim.api.nvim_win_set_cursor(0, { vim.fn.line ".", 0 })
      return
    end
    org.action "org_mappings.meta_return"
    return
  end
  if line:match "^%s*|" then
    org.action "org_mappings.org_return" -- table row handling
    return
  end
  -- plain newline; "i" puts it at the front of typeahead so keys typed after <CR> stay in order
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, false, true), "ni", false)
end

return M
