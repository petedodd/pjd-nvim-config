# Starts the R language server (used by lua/plugins/r.lua) with a styler style that is safe for odin.
# Neovim sends `odin = TRUE` with formatting requests for odin code (lua/r_odin.lua); styler then only
# changes spacing, indentation and line breaks, as its token rules (adding { } to if/else) break odin.
# Usage: R --no-echo -f r_ls.R --args <Mason package dir>
options(languageserver.formatting_style = function(options) {
  scope <- if (isTRUE(options$odin)) "line_breaks" else "tokens"
  styler::tidyverse_style(scope = scope, indent_by = options$tabSize)
})

# The package library Mason built for the server
.libPaths(c(file.path(commandArgs(trailingOnly = TRUE)[1], "build"), .libPaths()))
languageserver::run()
