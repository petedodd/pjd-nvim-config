-- LaTeX setup, modelled on https://www.dmsussman.org/resources/vimandlatex/
-- VimTeX itself is imported in lua/community.lua; this file holds the local tweaks:
--   * PDF viewer with SyncTeX forward/inverse search: Skim on macOS, Zathura if installed, else Okular
--   * AUCTeX-style auto-fill (hard line breaks at 80 columns, M-q to refill a paragraph)
--   * VimTeX completion (citations, labels, commands, files) in blink.cmp
--   * LuaSnip auto-expanding math snippets (luasnippets/tex.lua)
--   * nabla.nvim math preview
-- Requires latexmk (VimTeX's default compiler; ships with TeX Live / MacTeX) and one of the viewers.

---@type LazySpec
return {
  {
    "lervag/vimtex",
    -- VimTeX reads its g: variables when it loads, so they must be set in init
    init = function()
      vim.g.vimtex_imaps_enabled = 0 -- LuaSnip handles math shortcuts instead of VimTeX's ` imaps
      if vim.fn.has "mac" == 1 then
        -- Skim (brew install --cask skim); VimTeX handles forward search and inverse search itself
        vim.g.vimtex_view_method = "skim"
        vim.g.vimtex_view_skim_sync = 1 -- move Skim to the cursor position after each compile
        vim.g.vimtex_view_skim_activate = 0 -- keep focus in the terminal
      elseif vim.fn.executable "zathura" == 1 then
        vim.g.vimtex_view_method = "zathura"
      else
        vim.g.vimtex_view_general_viewer = "okular"
        vim.g.vimtex_view_general_options = "--unique file:@pdf\\#src:@line@tex"
      end
      -- With cmdheight=0, VimTeX's async "Compilation completed" echo becomes a hit-enter prompt, and
      -- on nvim 0.13 that prompt arriving mid-typeahead (e.g. right after ,ll) trips an assertion in
      -- input_cmdatom.c and crashes nvim. Silence the echoes and report via vim.notify instead.
      vim.g.vimtex_compiler_silent = 1
      local grp = vim.api.nvim_create_augroup("vimtex_notify", { clear = true })
      for event, spec in pairs {
        VimtexEventCompileStarted = { "Compiler started", vim.log.levels.INFO },
        VimtexEventCompileSuccess = { "Compilation completed", vim.log.levels.INFO },
        VimtexEventCompileFailed = { "Compilation failed", vim.log.levels.ERROR },
        VimtexEventCompileStopped = { "Compiler stopped", vim.log.levels.INFO },
      } do
        vim.api.nvim_create_autocmd("User", {
          pattern = event,
          group = grp,
          callback = function() vim.schedule(function() vim.notify(spec[1], spec[2], { title = "VimTeX" }) end) end,
        })
      end
      vim.g.vimtex_quickfix_open_on_warning = 0 -- only pop the quickfix list for errors
      vim.g.vimtex_quickfix_ignore_filters = {
        "Underfull",
        "Overfull",
        "LaTeX Warning: .\\+ float specifier changed to",
        "Package hyperref Warning: Token not allowed in a PDF string",
      }
      -- VimTeX's formatter for gq/gw: keeps \item, \begin/\end, \\ and comments on their own lines
      -- when refilling, like AUCTeX's LaTeX-fill-paragraph.
      vim.g.vimtex_format_enabled = 1

      -- AUCTeX auto-fill-mode (Spacemacs latex layer default, fill-column 80): typing past column 80
      -- breaks the line at the last space. Existing long lines are only reflowed on M-q / gq.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "tex", "bib" },
        desc = "AUCTeX-style auto-fill for LaTeX",
        callback = function(args)
          vim.bo[args.buf].textwidth = 80
          -- t: auto-wrap text, c: auto-wrap comments (re-inserting %), q: allow gq on comments,
          -- j: drop the % when joining comment lines; remove l so long lines also get wrapped
          vim.opt_local.formatoptions:append "tcqj"
          vim.opt_local.formatoptions:remove "l"
          vim.keymap.set("n", "<M-q>", "gwip", { buffer = args.buf, desc = "Fill paragraph (AUCTeX M-q)" })
          vim.keymap.set("i", "<M-q>", "<C-o>gwip", { buffer = args.buf, desc = "Fill paragraph (AUCTeX M-q)" })
          vim.keymap.set("x", "<M-q>", "gw", { buffer = args.buf, desc = "Fill selection" })
        end,
      })
    end,
  },

  -- VimTeX completion source (citations from .bib, \ref labels, commands, environments, files)
  {
    "Saghen/blink.cmp",
    optional = true,
    dependencies = { "micangl/cmp-vimtex", "Saghen/blink.compat" },
    opts = {
      sources = {
        per_filetype = { tex = { "vimtex", inherit_defaults = true } },
        providers = {
          vimtex = { name = "vimtex", module = "blink.compat.source", score_offset = 15 },
        },
      },
    },
  },

  -- Snippets: enable auto-expanding snippets (math-mode shortcuts in luasnippets/tex.lua) and let
  -- <C-s> in visual mode capture a selection for snippets that wrap it (select text, <C-s>, "bf").
  -- (Not <Tab>, which AstroNvim uses to indent a visual selection.)
  {
    "L3MON4D3/LuaSnip",
    opts = {
      enable_autosnippets = true,
      store_selection_keys = "<C-s>",
      update_events = { "TextChanged", "TextChangedI" },
    },
  },

  -- Math preview: renders the equation under the cursor as ASCII art (popup), or every equation in
  -- the buffer as virtual lines. Works in any terminal; uses the treesitter latex parser.
  {
    "jbyuki/nabla.nvim",
    ft = { "tex", "markdown", "quarto", "rmd" },
    keys = {
      { "<LocalLeader>p", function() require("nabla").popup() end, ft = { "tex", "markdown", "quarto", "rmd" }, desc = "Preview math under cursor" },
      { "<LocalLeader>P", function() require("nabla").toggle_virt() end, ft = { "tex", "markdown", "quarto", "rmd" }, desc = "Toggle inline math preview" },
    },
  },
}
