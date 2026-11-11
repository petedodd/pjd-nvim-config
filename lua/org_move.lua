-- Emacs-style M-up / M-down for org buffers (used by lua/plugins/orgmode.lua).
--   heading line   -> move the heading with its subtree past the previous/next sibling heading
--   list item line -> move the item with its sub-items past the previous/next sibling item
--   anything else  -> move the current line up/down
local M = {}

-- Line is a plain-list item. A '*' bullet must be indented, otherwise it is a headline.
local function is_list_item(line)
  return line:match "^%s*[-+]%s" or line:match "^%s+%*%s" or line:match "^%s*%d+[.)]%s"
end

local function is_headline(line) return line:match "^%*+%s" end

-- 0-based first and last row covered by a node (a node ending at column 0 stops on the row before)
local function rows(node)
  local sr, _, er, ec = node:range()
  if ec == 0 and er > sr then er = er - 1 end
  return sr, er
end

local function listitem_at_cursor()
  local row = vim.fn.line "." - 1
  local col = #vim.api.nvim_get_current_line():match "^%s*" -- the bullet, not the indent
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "org")
  if not ok or not parser then return nil end
  parser:parse()
  local node = vim.treesitter.get_node { bufnr = 0, pos = { row, col }, ignore_injections = true }
  while node and node:type() ~= "listitem" do
    if node:type() == "list" then
      -- on a list's first line the node is the list itself; pick the item that starts here
      for child in node:iter_children() do
        if child:named() and child:type() == "listitem" and child:start() == row then return child end
      end
      return nil
    end
    node = node:parent()
  end
  return node
end

-- Swap two blocks of lines: first = rows a1..a2, second = rows b1..b2 (a2 < b1, 0-based).
-- Lines between them stay in the middle. Returns the new start row of each block.
local function swap(a1, a2, b1, b2)
  local lines = vim.api.nvim_buf_get_lines(0, a1, b2 + 1, false)
  local na, nb = a2 - a1 + 1, b2 - b1 + 1
  local A = vim.list_slice(lines, 1, na)
  local gap = vim.list_slice(lines, na + 1, #lines - nb)
  local B = vim.list_slice(lines, #lines - nb + 1, #lines)
  local out = {}
  vim.list_extend(out, B)
  vim.list_extend(out, gap)
  vim.list_extend(out, A)
  vim.api.nvim_buf_set_lines(0, a1, b2 + 1, false, out)
  return a1 + nb + #gap, a1 -- new start of A, new start of B
end

local function move_item(item, dir)
  local sib = dir < 0 and item:prev_named_sibling() or item:next_named_sibling()
  if not sib or sib:type() ~= "listitem" then
    vim.notify("No sibling item to move past", vim.log.levels.WARN)
    return
  end
  local cur = vim.api.nvim_win_get_cursor(0)
  local i1, i2 = rows(item)
  local s1, s2 = rows(sib)
  local offset = cur[1] - 1 - i1
  local new_item_start
  if dir < 0 then
    _, new_item_start = swap(s1, s2, i1, i2)
  else
    new_item_start = swap(i1, i2, s1, s2)
  end
  vim.api.nvim_win_set_cursor(0, { new_item_start + offset + 1, cur[2] })
end

local function move_line(dir)
  local lnum = vim.fn.line "."
  if (dir < 0 and lnum == 1) or (dir > 0 and lnum == vim.fn.line "$") then return end
  local col = vim.fn.col "."
  -- swap lines directly: :move would treat a closed fold as one block
  local r = lnum - 1
  if dir < 0 then
    swap(r - 1, r - 1, r, r)
  else
    swap(r, r, r + 1, r + 1)
  end
  vim.fn.cursor(lnum + dir, col)
end

local function move(dir)
  local line = vim.api.nvim_get_current_line()
  if is_headline(line) then
    -- orgmode uses :move, whose "N lines moved" message becomes a hit-enter prompt with cmdheight=0
    local report = vim.o.report
    vim.o.report = 99999
    local ok, err =
      pcall(require("orgmode").action, dir < 0 and "org_mappings.move_subtree_up" or "org_mappings.move_subtree_down")
    vim.o.report = report
    if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
  elseif is_list_item(line) then
    local item = listitem_at_cursor()
    if item then
      move_item(item, dir)
    else
      move_line(dir)
    end
  else
    move_line(dir)
  end
end

function M.up() move(-1) end
function M.down() move(1) end

return M
