-- Auto-format Markdown tables (aligns columns as you type/edit)
-- https://github.com/dhruvasagar/vim-table-mode

---@type LazySpec
return {
  "dhruvasagar/vim-table-mode",
  ft = "markdown",
  init = function()
    vim.g.table_mode_always_active = 1 -- keep tables aligned automatically, no toggle needed
    vim.g.table_mode_corner = "|" -- use markdown-style "|" corners instead of the org-mode default "+"
    vim.g.table_mode_toggle_map = "" -- disable default <Leader>tm mapping, unused here
  end,
}
