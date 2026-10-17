-- Visual undo tree: browse every branch of the undo history and jump to any state
-- https://github.com/jiaoshijie/undotree (pure-Lua port of mbbill/undotree)
-- Undo history persists across sessions because AstroNvim sets `undofile`.

---@type LazySpec
return {
  "jiaoshijie/undotree",
  lazy = true, -- loaded on first require("undotree") from the mapping below
  opts = {},
  dependencies = {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = {
          ["<Leader>U"] = { function() require("undotree").toggle() end, desc = "Toggle undo tree" },
        },
      },
    },
  },
}
