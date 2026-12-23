-- Snacks overrides on top of AstroNvim's defaults
-- Inline image rendering in documents (markdown images, LaTeX math, Mermaid diagrams), which
-- AstroNvim disables. Needs a kitty-graphics terminal (kitty/Ghostty/WezTerm); Mermaid also needs `mmdc`.

---@type LazySpec
return {
  {
    "folke/snacks.nvim",
    opts = {
      image = { doc = { enabled = true } },
      -- Home screen (<Leader>h) banner
      dashboard = {
        preset = {
          header = table.concat({
            "██████       ██ ██████ ",
            "██   ██      ██ ██   ██",
            "██████       ██ ██   ██",
            "██      ██   ██ ██   ██",
            "██       █████  ██████ ",
            "",
            "███    ██ ██    ██ ██ ███    ███",
            "████   ██ ██    ██ ██ ████  ████",
            "██ ██  ██ ██    ██ ██ ██ ████ ██",
            "██  ██ ██  ██  ██  ██ ██  ██  ██",
            "██   ████   ████   ██ ██      ██",
          }, "\n"),
        },
      },
    },
  },
  {
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = { highlights = { init = { SnacksDashboardHeader = { fg = "#ffd75f", bold = true } } } }, -- yellow banner
  },
}
