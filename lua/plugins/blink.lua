-- blink.cmp tweaks.
--   * Command line (`:`, `/`): <Up>/<Down> also move through the completion menu when it is open;
--     with no menu they fall back to normal command-history recall.

---@type LazySpec
return {
  "Saghen/blink.cmp",
  opts = {
    cmdline = {
      keymap = {
        ["<Up>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
      },
    },
  },
}
