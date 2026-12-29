-- AstroCommunity: import any community modules here
-- We import this file in `lazy_setup.lua` before the `plugins/` folder.
-- This guarantees that the specs are processed before any user plugins.

---@type LazySpec
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.lua" },

  -- Python IDE support: treesitter, debugpy/nvim-dap-python, venv-selector,
  -- neotest-python, basedpyright (types) and ruff (lint + format)
  { import = "astrocommunity.pack.python.base" },
  { import = "astrocommunity.pack.python.basedpyright" },
  { import = "astrocommunity.pack.python.ruff" },
  -- Test runner UI (<Leader>T…); pack.python.base adds the neotest-python (pytest) adapter
  { import = "astrocommunity.test.neotest" },

  -- Julia: julials (LanguageServer.jl via Mason), treesitter, LaTeX-symbol completion (\alpha<Tab> → α)
  { import = "astrocommunity.pack.julia" },

  -- Compiled languages (local extras incl. Fortran, gdb debugging, format-on-save policy: lua/plugins/compiled.lua)
  -- C/C++: clangd (Mason), clangd_extensions, cmake-tools.nvim, codelldb debugger, treesitter c/cpp/cuda
  { import = "astrocommunity.pack.cpp" },
  -- CMakeLists.txt: neocmakelsp + treesitter
  { import = "astrocommunity.pack.cmake" },
  -- Rust: rustaceanvim (rust-analyzer from rustup, clippy on save), crates.nvim for Cargo.toml, TOML (taplo)
  { import = "astrocommunity.pack.rust" },

  -- Inline variable values while debugging (Python via nvim-dap-python)
  { import = "astrocommunity.debugging.nvim-dap-virtual-text" },

  -- GitHub Copilot: inline ghost-text suggestions (copilot.lua), keys wired into blink.cmp
  { import = "astrocommunity.completion.copilot-lua-cmp" },

  -- Claude Code (needs the `claude` CLI): runs it in a split, shares file/selection, shows edits as diffs (<Leader>A...)
  { import = "astrocommunity.ai.claudecode-nvim" },

  -- LaTeX: VimTeX (compile, view, motions, text objects, cs/ds/ts surround commands) + which-key labels;
  -- disables treesitter highlighting for latex so VimTeX's syntax (and its math-zone detection) is used.
  -- Local config (viewer, auto-fill, snippets, math preview) lives in lua/plugins/latex.lua.
  { import = "astrocommunity.markdown-and-latex.vimtex" },

  -- Magit-like git management
  { import = "astrocommunity.git.neogit" },
  { import = "astrocommunity.git.diffview-nvim" },
  {
    "AstroNvim/astrocore",
    opts = {
      mappings = {
        n = {
          ["<Leader>gv"] = { "<Cmd>DiffviewOpen<CR>", desc = "Open Diffview" },
          ["<Leader>gV"] = { "<Cmd>DiffviewClose<CR>", desc = "Close Diffview" },
        },
      },
    },
  },

  -- import/override with your plugins folder
}
