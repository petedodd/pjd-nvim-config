-- R IDE support: send code to an R console, object browser, help, Rmd/Quarto chunks
-- https://github.com/R-nvim/R.nvim
-- Requires the R package `languageserver` (install.packages("languageserver")) for LSP features;
-- R.nvim installs its own helper R package (nvimcom) automatically on first use.

---@type LazySpec
return {
  "R-nvim/R.nvim",
  lazy = false, -- R.nvim manages its own filetype-based activation
  config = function() require("r").setup {} end,
}
