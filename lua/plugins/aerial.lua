-- aerial's treesitter backend errors on nvim 0.12 for these filetypes; use non-treesitter backends
---@type LazySpec
return {
  "stevearc/aerial.nvim",
  opts = {
    backends = {
      python = { "lsp" },
      r = { "lsp" },
      rmd = { "lsp" },
      markdown = { "markdown" },
    },
  },
}
