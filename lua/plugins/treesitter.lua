-- Treesitter parsers and highlighting. AstroNvim v6 configures these through AstroCore; options set on
-- nvim-treesitter itself are ignored. Building parsers needs the `tree-sitter` CLI: AstroNvim installs it
-- with Mason if it is missing (Mason's build needs glibc 2.39+; see scripts/install-prereqs.sh for older systems).

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      -- VimTeX highlights LaTeX: its syntax is what detects math zones (snippets, `ts$`, ...). The VimTeX
      -- community pack still switches treesitter off the pre-v6 way, which no longer has any effect.
      highlight = function(lang) return lang ~= "latex" end,
      -- Added to the parsers from AstroNvim and the community packs
      ensure_installed = {
        "lua",
        "vim",
        "r",
        "rnoweb", -- Sweave (.Rnw)
        "yaml", -- R.nvim needs it for the header of R Markdown / Quarto / Sweave files
        "toml", -- Cargo.toml, pyproject.toml, Julia Project.toml, ...
        "latex", -- not used for highlighting (see above), but needed by nabla.nvim math preview
        "bibtex",
        "commonlisp", -- Lisp; also used for Emacs Lisp (.el files get filetype "lisp")
        -- Occasional-use languages: highlighting only (no LSP), preinstalled so they work offline
        "javascript",
        "typescript",
        "tsx",
        "json",
        "html",
        "css",
        "ruby",
        "gnuplot",
        "matlab", -- Stata has no treesitter parser; it uses the runtime's syntax/stata.vim
        -- add more arguments for adding more treesitter parsers
      },
    },
  },
}
