-- Reopen a running console whose window was closed (R.nvim or iron.nvim), so Ctrl+Enter /
-- Ctrl+Shift+Enter bring it back instead of sending to an invisible buffer.
local M = {}

local function visible(buf)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == buf then return true end
  end
  return false
end

-- Show terminal buffer `buf` if it is not in the current tab: a vertical split on the right
-- (40%), or below (35%) when `horizontal`. The cursor, window and mode stay in the script.
function M.ensure(buf, horizontal)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) or visible(buf) then return end
  local win, pos = vim.api.nvim_get_current_win(), vim.api.nvim_win_get_cursor(0)
  local insert = vim.api.nvim_get_mode().mode:sub(1, 1) == "i"
  if horizontal then
    vim.cmd(("botright %dsplit"):format(math.floor(vim.o.lines * 0.35)))
  else
    vim.cmd(("botright %dvsplit"):format(math.floor(vim.o.columns * 0.4)))
  end
  vim.api.nvim_win_set_buf(0, buf)
  vim.cmd "normal! G" -- show the latest output
  vim.api.nvim_set_current_win(win)
  pcall(vim.api.nvim_win_set_cursor, win, pos)
  if insert then vim.cmd "startinsert" else vim.cmd "stopinsert" end
end

return M
