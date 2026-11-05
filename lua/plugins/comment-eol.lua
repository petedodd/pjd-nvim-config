-- Emacs-style end-of-line comment (like M-; / comment-dwim on a single line).
--   * line already has a trailing comment -> jump into it (insert mode)
--   * blank line                          -> insert an indented comment
--   * otherwise                           -> append " <leader> " and start typing
-- Uses the buffer's 'commentstring'. R uses "## " for whole-line comments
-- (see r.lua) but ESS convention is a single "#" for end-of-line comments.

local eol_leader_override = { r = "#", rmd = "#", quarto = "#" }

local function comment_parts()
  local cs = vim.bo.commentstring
  if cs == "" or not cs:find "%%s" then cs = "# %s" end
  local left, right = cs:match "^(.-)%%s(.-)$"
  left, right = vim.trim(left), vim.trim(right)
  return left, right
end

local function in_comment(row, col)
  local ok, caps = pcall(vim.treesitter.get_captures_at_pos, 0, row, col)
  if not ok or not caps or #caps == 0 then return nil end -- unknown
  for _, c in ipairs(caps) do
    if c.capture:find "comment" then return true end
  end
  return false
end

local function comment_eol()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]
  local left, right = comment_parts()

  -- Blank line: indented whole-line comment
  if line:match "^%s*$" then
    local text = line .. left .. " "
    local tail = right ~= "" and (" " .. right) or ""
    vim.api.nvim_buf_set_lines(0, row, row + 1, false, { text .. tail })
    vim.api.nvim_win_set_cursor(0, { row + 1, #text })
    if tail == "" then vim.cmd "startinsert!" else vim.cmd "startinsert" end
    return
  end

  local eol_left = eol_leader_override[vim.bo.filetype] or left

  -- Existing trailing comment: jump to just after its leader
  local search_from = 1
  while true do
    local s, e = line:find(vim.pesc(eol_left), search_from)
    if not s then break end
    if s > 1 and line:sub(1, s - 1):match "%S" and in_comment(row, s - 1) ~= false then
      local col = e
      if line:sub(col + 1, col + 1) == " " then col = col + 1 end
      vim.api.nvim_win_set_cursor(0, { row + 1, col })
      if col >= #line then vim.cmd "startinsert!" else vim.cmd "startinsert" end
      return
    end
    search_from = e + 1
  end

  -- Append a new trailing comment
  local base = line:gsub("%s+$", "")
  local text = base .. " " .. eol_left .. " "
  local tail = right ~= "" and (" " .. right) or ""
  vim.api.nvim_buf_set_lines(0, row, row + 1, false, { text .. tail })
  vim.api.nvim_win_set_cursor(0, { row + 1, #text })
  if tail == "" then vim.cmd "startinsert!" else vim.cmd "startinsert" end
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      n = {
        ["<C-;>"] = { comment_eol, desc = "Comment at end of line" },
        ["gcA"] = { comment_eol, desc = "Comment at end of line" },
      },
      i = {
        ["<C-;>"] = { comment_eol, desc = "Comment at end of line" },
      },
    },
  },
}
