-- Insert or update a roxygen2 block for the R function at the cursor, like ESS's
-- ess-roxy-update-entry (C-c C-o C-o). Used by lua/plugins/r.lua (,xr and :RRoxygen).
--
--   * No block above the function: insert a skeleton (Title, one @param per argument, @return,
--     @export) and select "Title" so typing replaces it.
--   * Block already there: add an @param line for every argument that has none, in argument
--     order, next to its neighbours' @param lines. Existing text is never changed; @param lines
--     for arguments the function no longer has are only reported.
--
-- The cursor can be anywhere in the function (or its call, e.g. `f <- function(...)`) or on the
-- roxygen block itself. Works in R files and in R chunks of Rmd/Quarto documents. For a function
-- nested in a top-level call (setGeneric("f", function(x) ...)), the innermost function's
-- arguments are used and the block goes above the whole call.
local M = {}

local function is_rox(line) return line ~= nil and line:match "^%s*#'" ~= nil end

local function warn(msg) vim.notify(msg, vim.log.levels.WARN, { title = "roxygen" }) end

-- Top-level statement and the function definition whose arguments are documented.
local function find_function(bufnr, row)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  -- on the roxygen block: use the first line below it
  while is_rox(lines[row + 1]) do
    row = row + 1
  end
  local line = lines[row + 1]
  if not line or line:match "^%s*$" then return nil end
  local col = #line:match "^%s*"

  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then return nil end
  parser:parse(true)
  local node = vim.treesitter.get_node { bufnr = bufnr, pos = { row, col }, ignore_injections = false }
  -- not R code (e.g. Rmd prose)
  if not node or node:tree():root():type() ~= "program" then return nil end
  -- at the very start of the document get_node gives the root: take the statement on this row
  if node:type() == "program" then
    for child in node:iter_children() do
      local s, _, e = child:range()
      if child:named() and s <= row and row <= e then
        node = child
        break
      end
    end
    if node:type() == "program" then return nil end
  end

  local innermost
  while node and node:parent() do
    if not innermost and node:type() == "function_definition" then innermost = node end
    if node:parent():type() == "program" then break end
    node = node:parent()
  end
  if not node then return nil end
  if node:type() == "function_definition" then return node, node end
  if node:type() == "binary_operator" then
    local rhs = node:field("rhs")[1]
    while rhs and rhs:type() == "binary_operator" do -- f <- g <- function(...)
      rhs = rhs:field("rhs")[1]
    end
    if rhs and rhs:type() == "function_definition" then return node, rhs end
  end
  if innermost then return node, innermost end
  return nil
end

local function arg_names(bufnr, fn)
  local names = {}
  local params = fn:field("parameters")[1]
  if not params then return names end
  for p in params:iter_children() do
    if p:type() == "parameter" then
      local name = p:field("name")[1]
      if name then table.insert(names, vim.treesitter.get_node_text(name, bufnr)) end
    end
  end
  return names
end

-- @param names documented on a block line ("@param x,y desc" documents x and y)
local function param_names(line)
  local list = line:match "^%s*#'%s*@param%s+([^%s]+)"
  if not list then return nil end
  return vim.split(list, ",", { trimempty = true })
end

-- Block lines are 0-indexed buffer rows [first, last].
local function block_range(bufnr, stmt_row)
  local first = stmt_row
  while first > 0 and is_rox(vim.api.nvim_buf_get_lines(bufnr, first - 1, first, false)[1]) do
    first = first - 1
  end
  if first == stmt_row then return nil end
  return first, stmt_row - 1
end

-- Row after which a new "@param name" goes: after the @param entry (with its continuation lines)
-- of the closest earlier argument that has one, else before the first @param, else before the
-- first tag other than @title/@description/@details, else at the end of the block.
local function insert_row(lines, first, args, idx)
  local entry_end = {} -- name -> last row of its @param entry
  local first_param, first_tag
  for r = first, first + #lines - 1 do
    local line = lines[r - first + 1]
    local names = param_names(line)
    local tag = line:match "^%s*#'%s*@(%w+)"
    if tag and not first_tag and not vim.tbl_contains({ "title", "description", "details" }, tag) then
      first_tag = r
    end
    if names then
      first_param = first_param or r
      local stop = r
      while stop + 1 <= first + #lines - 1 and not lines[stop + 1 - first + 1]:match "^%s*#'%s*@" do
        stop = stop + 1
      end
      for _, n in ipairs(names) do
        entry_end[n] = stop
      end
    end
  end
  for j = idx - 1, 1, -1 do
    if entry_end[args[j]] then
      -- skip blank "#'" lines at the end of that entry
      local r = entry_end[args[j]]
      while r > first and lines[r - first + 1]:match "^%s*#'%s*$" do
        r = r - 1
      end
      return r + 1
    end
  end
  if first_param then return first_param end
  if first_tag then return first_tag end
  return first + #lines
end

function M.insert_or_update(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local stmt, fn = find_function(bufnr, row)
  if not stmt then return warn "No R function at the cursor" end

  local stmt_row = stmt:start()
  local indent = vim.api.nvim_buf_get_lines(bufnr, stmt_row, stmt_row + 1, false)[1]:match "^%s*"
  local args = arg_names(bufnr, fn)
  local first = block_range(bufnr, stmt_row)

  if not first then
    local block = { "#' Title", "#'" }
    for _, a in ipairs(args) do
      table.insert(block, "#' @param " .. a)
    end
    if #args > 0 then table.insert(block, "#'") end
    vim.list_extend(block, { "#' @return", "#' @export" })
    for k, l in ipairs(block) do
      block[k] = indent .. l
    end
    vim.api.nvim_buf_set_lines(bufnr, stmt_row, stmt_row, false, block)
    -- select "Title" (select mode: typing replaces it)
    vim.api.nvim_win_set_cursor(0, { stmt_row + 1, #indent + 3 })
    -- "i": ahead of any keys already typed, so they replace the selection
    vim.api.nvim_feedkeys(vim.keycode "v4l<C-g>", "ni", false)
    return
  end

  local added, first_added = {}, nil
  for idx, a in ipairs(args) do
    local _, last = block_range(bufnr, stmt_row)
    local lines = vim.api.nvim_buf_get_lines(bufnr, first, last + 1, false)
    local documented = false
    for _, l in ipairs(lines) do
      if vim.tbl_contains(param_names(l) or {}, a) then documented = true end
    end
    if not documented then
      local r = insert_row(lines, first, args, idx)
      vim.api.nvim_buf_set_lines(bufnr, r, r, false, { indent .. "#' @param " .. a })
      stmt_row = stmt_row + 1
      for k, v in pairs(added) do -- rows at or below r shift down
        if v >= r then added[k] = v + 1 end
      end
      added[a] = r
    end
  end

  local _, last = block_range(bufnr, stmt_row)
  local stale = {}
  for _, l in ipairs(vim.api.nvim_buf_get_lines(bufnr, first, last + 1, false)) do
    for _, n in ipairs(param_names(l) or {}) do
      if not vim.tbl_contains(args, n) then table.insert(stale, n) end
    end
  end

  local names = {}
  for _, a in ipairs(args) do
    if added[a] then
      table.insert(names, a)
      first_added = math.min(first_added or added[a], added[a])
    end
  end
  local msg = #names > 0 and ("Added @param " .. table.concat(names, ", ")) or "Roxygen block is up to date"
  if #stale > 0 then
    msg = msg .. "\nNot arguments of this function: " .. table.concat(stale, ", ")
  end
  vim.notify(msg, #stale > 0 and vim.log.levels.WARN or vim.log.levels.INFO, { title = "roxygen" })
  if first_added then
    local l = vim.api.nvim_buf_get_lines(bufnr, first_added, first_added + 1, false)[1]
    vim.api.nvim_win_set_cursor(0, { first_added + 1, #l })
  end
end

-- ESS-style continuation: <CR> / o / O on a "#'" line start the next line with "#' ". Done by
-- adding the r and o flags to 'formatoptions' only while the cursor is on such a line, so
-- ordinary "##" comments still don't continue.
function M.continue_comments(bufnr)
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "InsertEnter", "BufEnter" }, {
    buffer = bufnr,
    desc = "Continue roxygen #' comments on new lines",
    callback = function()
      local fo = vim.bo[bufnr].formatoptions:gsub("[ro]", "")
      if is_rox(vim.api.nvim_get_current_line()) then fo = fo .. "ro" end
      if fo ~= vim.bo[bufnr].formatoptions then vim.bo[bufnr].formatoptions = fo end
    end,
  })
end

return M
