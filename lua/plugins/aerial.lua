-- aerial's treesitter backend errors on nvim 0.12 (iter_matches now returns node lists; fixed in
-- aerial v3.1, but AstroNvim pins ^2.2), so drop the treesitter backend everywhere.
---@type LazySpec
return {
  "stevearc/aerial.nvim",
  opts = {
    backends = {
      ["_"] = { "lsp", "markdown", "asciidoc", "man" },
      markdown = { "markdown" },
      tex = { "lsp" }, -- no tex LSP configured, so effectively off; use VimTeX's ToC (,lt) instead
    },
  },
}
