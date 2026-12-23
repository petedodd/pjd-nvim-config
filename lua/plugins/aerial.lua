-- Symbols outline: treesitter covers files with no language server attached.
---@type LazySpec
return {
  "stevearc/aerial.nvim",
  opts = {
    backends = {
      ["_"] = { "lsp", "treesitter", "markdown", "asciidoc", "man" },
      markdown = { "markdown" },
      tex = { "lsp" }, -- no tex LSP configured, so effectively off; use VimTeX's ToC (,lt) instead
    },
  },
}
