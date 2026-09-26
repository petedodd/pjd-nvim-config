-- R IDE support: send code to an R console, object browser, help, Rmd/Quarto chunks
-- https://github.com/R-nvim/R.nvim
-- Requires the R package `languageserver` (install.packages("languageserver")) for LSP features;
-- R.nvim installs its own helper R package (nvimcom) automatically on first use.

---@type LazySpec
return {
  "R-nvim/R.nvim",
  lazy = false, -- R.nvim manages its own filetype-based activation
  config = function()
    require("r").setup {}
    -- Emacs/ESS-style whole-line comments ("## ") instead of Neovim's R default ("# ").
    -- Runs after ftplugin/r.vim so it wins; re-fires on every new R buffer.
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "r",
      desc = "Use '##' for R line/block comments (gcc, gc, <Leader>/)",
      callback = function() vim.bo.commentstring = "## %s" end,
    })
  end,
}
