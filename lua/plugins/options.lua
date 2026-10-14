-- Vim options (merged into AstroCore's defaults)

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    options = {
      opt = {
        wrap = true, -- soft-wrap long lines (AstroNvim defaults to nowrap)
        linebreak = true, -- wrap at word boundaries rather than mid-word
      },
    },
  },
}
