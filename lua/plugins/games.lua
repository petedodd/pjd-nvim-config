-- Games for idle moments. Lazy-loaded on their commands, so they cost nothing at startup.
--
-- Tetris: https://github.com/alec-gibson/nvim-tetris (Fennel, ships pre-compiled Lua).
-- SRS rotation with wall kicks, ghost piece, lock delay, a new level every 10 lines.
-- Arrows move/rotate, Space hard-drops. Colours need `termguicolors` (AstroNvim sets it).
--
-- No Pong plugin is included: none of the Neovim Pong plugins are maintained or mature.

---@type LazySpec
return {
  {
    "alec-gibson/nvim-tetris",
    cmd = "Tetris",
  },
}
