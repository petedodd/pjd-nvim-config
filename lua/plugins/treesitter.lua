-- Customize Treesitter

---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    -- nvim-treesitter (master, frozen) calls `tree-sitter generate --no-bindings`, a flag removed in
    -- tree-sitter CLI 0.25+. Parsers that must be generated from grammar.js (e.g. latex) then fail.
    require("nvim-treesitter.install").ts_generate_args =
      { "generate", "--abi", tostring(vim.treesitter.language_version) }
    -- Only insert new parsers, do not replace the ones added by community packs
    opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
      "lua",
      "vim",
      "r",
      "rnoweb", -- Sweave (.Rnw)
      "yaml", -- R.nvim needs it for the header of R Markdown / Quarto / Sweave files
      "toml", -- Cargo.toml, pyproject.toml, Julia Project.toml, ...
      "latex", -- not used for highlighting (VimTeX does that), but needed by nabla.nvim math preview
      "bibtex",
      "commonlisp", -- Lisp; also used for Emacs Lisp (.el files get filetype "lisp")
      -- Occasional-use languages: highlighting only (no LSP), preinstalled so they work offline / on HPC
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
    })
    -- latex is the one parser here that must be generated from grammar.js, so it needs a working
    -- tree-sitter CLI. Mason's prebuilt binary needs glibc 2.39, which older HPC systems (e.g.
    -- Stanage, RHEL 8) lack; there, skip latex instead of erroring at every startup. Only probe
    -- when the parser is not yet installed, so normal startups spawn nothing.
    if #vim.api.nvim_get_runtime_file("parser/latex.so", false) == 0 then
      local ok = pcall(function()
        local r = vim.system({ "tree-sitter", "--version" }):wait()
        assert(r.code == 0)
      end)
      if not ok then
        opts.ensure_installed = vim.tbl_filter(function(p) return p ~= "latex" end, opts.ensure_installed)
      end
    end
  end,
  init = function()
    -- nvim-treesitter (master) markdown injections break code fences on nvim 0.12; use the runtime's own query.
    -- Must be set at startup, before the first markdown parse caches the broken one.
    local f = io.open(vim.env.VIMRUNTIME .. "/queries/markdown/injections.scm")
    if f then
      vim.treesitter.query.set("markdown", "injections", f:read "*a")
      f:close()
    end
  end,
}
