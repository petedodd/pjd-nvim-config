-- <Leader>W: window (split) menu, the counterpart of AstroNvim's <Leader>b buffer menu.
-- Everything here closes *windows* only: buffers stay in the tabline and REPLs keep running hidden.

local function warn(msg) vim.notify(msg, vim.log.levels.WARN, { title = "Windows" }) end

local function is_float(win) return vim.api.nvim_win_get_config(win).relative ~= "" end

--- Non-floating windows in the current tab
local function split_wins() return vim.tbl_filter(function(w) return not is_float(w) end, vim.api.nvim_tabpage_list_wins(0)) end

local function close(win)
  local ok, err = pcall(vim.api.nvim_win_close, win, false)
  if not ok then warn(tostring(err)) end
end

local function close_others()
  if is_float(0) then return warn "In a floating window" end
  vim.cmd.only()
end

local function close_neighbour(dir)
  return function()
    local nr = vim.fn.winnr(dir)
    if nr == 0 or nr == vim.fn.winnr() then return warn "No window in that direction" end
    close(vim.fn.win_getid(nr))
  end
end

local function pick_and_close()
  if #split_wins() < 2 then return warn "Only one window" end
  local win = require("window-picker").pick_window {
    hint = "floating-big-letter", -- the global statusline can't show one letter per window
    filter_func = split_wins, -- offer every split: current, sidebars and terminals included
  }
  if win then close(win) end
end

-- Keep ordinary files (buftype "" or "acwrite") and both sides of a diff; close the rest
local function close_sidebars()
  local others, kept = {}, 0
  for _, win in ipairs(split_wins()) do
    local buftype = vim.bo[vim.api.nvim_win_get_buf(win)].buftype
    if buftype == "" or buftype == "acwrite" or vim.wo[win].diff then
      kept = kept + 1
    else
      table.insert(others, win)
    end
  end
  if kept == 0 then return warn "No file window to keep" end
  for _, win in ipairs(others) do
    if vim.api.nvim_win_is_valid(win) then close(win) end
  end
end

-- Zoom: show the current buffer alone in a temporary tab; the original tab's layout is never touched.
local function toggle_zoom()
  local origin = vim.t.zoom_origin
  if not origin then
    if is_float(0) then return warn "In a floating window" end
    if #split_wins() < 2 then return warn "Only one window" end
    local win, bufs = vim.api.nvim_get_current_win(), vim.t.bufs
    vim.cmd "tab split"
    vim.t.zoom_origin = win
    vim.t.bufs = bufs -- AstroNvim's tabline is per tab: carry the buffer list over
    return
  end

  if #vim.api.nvim_list_tabpages() < 2 then
    vim.t.zoom_origin = nil
    return warn "The original layout has been closed"
  end
  local zoom_tab, buf, view = vim.api.nvim_get_current_tabpage(), vim.api.nvim_get_current_buf(), vim.fn.winsaveview()
  local bufs = vim.t.bufs
  if vim.api.nvim_win_is_valid(origin) then
    vim.api.nvim_set_current_win(origin)
    vim.t.bufs = bufs -- keep files opened while zoomed
    if vim.api.nvim_get_current_buf() == buf then vim.fn.winrestview(view) end
  else
    vim.cmd.tabprevious()
  end
  vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(zoom_tab))
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@param opts AstroCoreOpts
  opts = function(_, opts)
    local n = opts.mappings.n
    n["<Leader>W"] = { desc = require("astroui").get_icon("Window", 1, true) .. "Windows" }
    n["<Leader>Wc"] = { close_others, desc = "Close all windows except current" }
    n["<Leader>Wh"] = { close_neighbour "h", desc = "Close window to the left" }
    n["<Leader>Wj"] = { close_neighbour "j", desc = "Close window below" }
    n["<Leader>Wk"] = { close_neighbour "k", desc = "Close window above" }
    n["<Leader>Wl"] = { close_neighbour "l", desc = "Close window to the right" }
    n["<Leader>Wd"] = { pick_and_close, desc = "Pick a window to close" }
    n["<Leader>Ws"] = { close_sidebars, desc = "Close sidebars, terminals, quickfix" }
    n["<Leader>Wz"] = { toggle_zoom, desc = "Toggle zoom" }
    n["<Leader><Tab>"] = { "<Cmd>tab split<CR>", desc = "Open current file in new tab page" }
    n["<Leader><S-Tab>"] = { "<Cmd>tabclose<CR>", desc = "Close tab page" }
  end,
}
