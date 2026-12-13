-- vim-illuminate's treesitter provider uses nvim-treesitter.locals (master), which crashes on nvim 0.12.
-- Upstream illuminate has since removed treesitter from its default providers; do the same here.
---@type LazySpec
return {
  "RRethy/vim-illuminate",
  opts = {
    providers = { "lsp", "regex" },
  },
  -- illuminate exposes configure(), not setup(), so lazy's default `opts` handling fails without this.
  config = function(_, opts) require("illuminate").configure(opts) end,
}
