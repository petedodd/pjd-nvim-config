-- Claude Code inside nvim: local overrides for the AstroCommunity module imported in lua/community.lua
-- https://github.com/coder/claudecode.nvim

---@type LazySpec
return {
  {
    "coder/claudecode.nvim",
    opts = {
      -- Not "snacks" (the default): with a Snacks terminal focused, :qa hangs nvim instead of quitting.
      terminal = { provider = "native" },
    },
  },
  {
    -- The module's icon (U+EC82) is missing from Ghostty's built-in Nerd Font, and Ghostty leaves the
    -- whole screen row blank when it cannot find a glyph (a bar across the <Leader> popup).
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = { icons = { Claude = "󰚩" } },
  },
}
