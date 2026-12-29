-- Claude Code inside nvim: local overrides for the AstroCommunity module imported in lua/community.lua
-- https://github.com/coder/claudecode.nvim

---@type LazySpec
return {
  "coder/claudecode.nvim",
  opts = {
    -- Not "snacks" (the default): with a Snacks terminal focused, :qa hangs nvim instead of quitting.
    terminal = { provider = "native" },
  },
}
