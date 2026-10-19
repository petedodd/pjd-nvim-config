-- Emacs Org mode: outlines, TODOs, agenda, capture, checkboxes, timestamps, clocking, export
-- https://github.com/nvim-orgmode/orgmode
-- Ships and compiles its own tree-sitter org parser on first load (needs a working C compiler).

---@type LazySpec
return {
  "nvim-orgmode/orgmode",
  event = "VeryLazy",
  ft = { "org" },
  opts = {
    org_agenda_files = "~/org/**/*",
    org_default_notes_file = "~/org/refile.org",
  },
  dependencies = {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = {
          ["<Leader>o"] = { desc = "Org" },
        },
      },
    },
  },
}
