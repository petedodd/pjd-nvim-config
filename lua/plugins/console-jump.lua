-- Window keys that don't clash with macOS:
--   <M-r>        jump between a script and its console (R.nvim / iron.nvim / any terminal)
--   <M-h/j/k/l>  resize splits (AstroNvim's <C-arrows> are taken by Mission Control / Spaces)
-- <M-...> is Option+key: Ghostty sends left Option as Alt (macos-option-as-alt = left).

local r_fts = { r = true, rmd = true, quarto = true, rnoweb = true, rhelp = true }
local iron_fts = { python = true, julia = true, matlab = true, stata = true, gnuplot = true }

local function is_term(buf) return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" end

local function win_of(buf)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == buf then return win end
  end
end

local function focus_console(buf)
  local win = win_of(buf)
  if not win then
    vim.cmd "botright vsplit"
    win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)
  end
  vim.api.nvim_set_current_win(win)
  vim.cmd.startinsert()
end

-- Console buffer belonging to the current filetype, if one is running
local function console_for(ft)
  if r_fts[ft] then
    local ok, term = pcall(require, "r.term.builtin")
    local buf = ok and term.get_buf_nr() or nil
    if buf and is_term(buf) then return buf end
  elseif iron_fts[ft] and package.loaded["iron.core"] then
    local meta = require("iron.state").get_repl(ft)
    if meta and meta.bufnr and is_term(meta.bufnr) then return meta.bufnr end
  end
end

-- Any other terminal: a visible one first, otherwise the most recently used hidden one
local function any_terminal()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if is_term(buf) then return buf end
  end
  local best, last = nil, -1
  for _, info in ipairs(vim.fn.getbufinfo { buflisted = 0 }) do
    if is_term(info.bufnr) and info.lastused > last then
      best, last = info.bufnr, info.lastused
    end
  end
  for _, info in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if is_term(info.bufnr) and info.lastused > last then
      best, last = info.bufnr, info.lastused
    end
  end
  return best
end

local function toggle_console()
  local cur = vim.api.nvim_get_current_buf()
  if is_term(cur) then
    -- back to the script we came from
    vim.cmd.stopinsert()
    local target = vim.g.console_jump_from
    if target and vim.api.nvim_win_is_valid(target) and target ~= vim.api.nvim_get_current_win() then
      vim.api.nvim_set_current_win(target)
    else
      vim.cmd.wincmd "p"
    end
    return
  end
  vim.g.console_jump_from = vim.api.nvim_get_current_win()
  local ft = vim.bo.filetype
  local buf = console_for(ft)
  if not buf and r_fts[ft] then
    return vim.notify("No R console running: start one with ,rf", vim.log.levels.WARN)
  end
  if not buf and iron_fts[ft] then
    vim.cmd "IronFocus" -- opens (or starts) the REPL for this filetype
    vim.cmd.startinsert()
    return
  end
  buf = buf or any_terminal()
  if buf then return focus_console(buf) end
  vim.cmd "ToggleTerm direction=vertical size=80"
end

local resize = {
  ["<M-h>"] = { "resize_left", "Resize split left" },
  ["<M-j>"] = { "resize_down", "Resize split down" },
  ["<M-k>"] = { "resize_up", "Resize split up" },
  ["<M-l>"] = { "resize_right", "Resize split right" },
}

local mappings = { n = {}, i = {}, t = {} }
for _, mode in ipairs { "n", "i", "t" } do
  mappings[mode]["<M-r>"] = { toggle_console, desc = "Jump to / back from console" }
end
for lhs, spec in pairs(resize) do
  local rhs = function() require("smart-splits")[spec[1]]() end
  mappings.n[lhs] = { rhs, desc = spec[2] }
  mappings.t[lhs] = { rhs, desc = spec[2] }
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = { mappings = mappings },
}
