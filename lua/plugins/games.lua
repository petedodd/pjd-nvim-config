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
-- DOOM: https://github.com/seandewar/actually-doom.nvim (on trial, 2026-12).
-- Runs a separate doomgeneric C process, compiled with `cc` on first :Doom (auto-rebuilt
-- when out of date). Shareware DOOM v1.9 WAD and a SoundFont are bundled. Draws with the
-- kitty graphics protocol (Ghostty supports it; local only, not over SSH). x fires, arrows
-- move, Alt+Left/Right strafe, Space uses, Esc menu, Ctrl-\ Ctrl-N leaves terminal mode.
--
-- Badders: https://github.com/petedodd/badders (badminton, needs Python 3.9+ on $PATH).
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
  {
    "petedodd/badders",
    cmd = "Badders",
  },
  {
    "seandewar/actually-doom.nvim",
    cmd = "Doom",
    opts = function()
      -- The plugin's default link command puts -lc -lm before the objects, which Ubuntu's
      -- linker (--as-needed) drops, giving "undefined reference to sin/pow/...". Same flags
      -- as the plugin's Linux defaults, but with the libraries after the objects. Linux only:
      -- on macOS these flags hide snprintf (the plugin uses -D_DARWIN_C_SOURCE there), and
      -- Apple's linker has no ordering problem, so the plugin defaults are used as-is.
      if vim.fn.has "linux" == 0 then return {} end
      local cflags = {
        "cc", "-std=c99", "-Wall", "-Wextra", "-Wpedantic", "-DNDEBUG", "-DFEATURE_SOUND",
        "-O3", "-g", "-D_POSIX_C_SOURCE=199309", "-D_GNU_SOURCE", "-flto=auto",
      }
      return {
        build = {
          cc = {
            compile_cmd = function(src, obj)
              return vim.list_extend(vim.deepcopy(cflags), { "-c", src, "-o", obj })
            end,
            link_cmd = function(objs, exe)
              local cmd = vim.list_extend(vim.deepcopy(cflags), { "-o", exe })
              return vim.list_extend(vim.list_extend(cmd, objs), { "-lm", "-lc" })
            end,
          },
        },
      }
    end,
  },
}
