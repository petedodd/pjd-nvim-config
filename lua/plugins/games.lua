-- Games for idle moments. Lazy-loaded on their commands, so they cost nothing at startup.
--
-- Tetris: https://github.com/alec-gibson/nvim-tetris (Fennel, ships pre-compiled Lua).
-- SRS rotation with wall kicks, ghost piece, lock delay, a new level every 10 lines.
-- Arrows move/rotate, Space hard-drops. Colours need `termguicolors` (AstroNvim sets it).
--
-- Killer Sheep: https://github.com/seandewar/killersheep.nvim (port of Vim's killersheep demo).
-- Shooter: h/l move the cannon, Space fires, Esc quits. Sound needs paplay or cvlc on $PATH.
--
-- Nvimesweeper: https://github.com/seandewar/nvimesweeper (Minesweeper). See :help nvimesweeper.
--
-- Playtime: https://github.com/rktjmp/playtime.nvim (solitaires, SET, Sweeper, ...).
-- Mouse-driven (AstroNvim sets mouse=a). Minimises itself when its window loses focus.
--
-- No Pong: no Neovim Pong plugin turned up when these were added (2026-11).

---@type LazySpec
return {
  {
    "alec-gibson/nvim-tetris",
    cmd = "Tetris",
  },
  {
    "seandewar/killersheep.nvim",
    cmd = "KillKillKill",
    opts = {}, -- defaults: gore on, h/l/Space keys
  },
  {
    "seandewar/nvimesweeper",
    cmd = "Nvimesweeper",
  },
  {
    "rktjmp/playtime.nvim",
    cmd = "Playtime",
  },
}
