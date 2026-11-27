-- Emacs-style line motions in insert mode:
--   <C-a>  first non-blank of the line (replaces Vim's "insert last inserted text")
--   <C-e>  end of the line (replaces Vim's "copy the character below the cursor")
-- <C-e> is also a blink.cmp key: AstroNvim binds it to "hide menu", and the Copilot community pack
-- rebinds it to "dismiss suggestion" with no fallback, which would swallow the key. The blink
-- keymap below chains all three: dismiss Copilot ghost text, else hide the menu, else go to end of line.

---@type LazySpec
return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        i = {
          ["<C-a>"] = { "<Cmd>normal! ^<CR>", desc = "Start of line (first non-blank)" },
          ["<C-e>"] = { "<End>", desc = "End of line" },
        },
      },
    },
  },
  {
    "Saghen/blink.cmp",
    opts = function(_, opts)
      opts.keymap = opts.keymap or {}
      opts.keymap["<C-e>"] = {
        function()
          local ok, copilot = pcall(require, "copilot.suggestion")
          if ok and copilot.is_visible() then
            copilot.dismiss()
            return true
          end
        end,
        "hide",
        "fallback",
      }
    end,
  },
}
