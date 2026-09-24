-- Customize Treesitter

---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    -- Only insert new parsers, do not replace the ones added by community packs
    opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
      "lua",
      "vim",
      "r",
      "rnoweb", -- Sweave (.Rnw)
      -- add more arguments for adding more treesitter parsers
    })
  end,
  init = function()
    -- nvim-treesitter (master) markdown injections break code fences on nvim 0.12; use the runtime's own query.
    -- Must be set at startup, before the first markdown parse caches the broken one.
    local f = io.open(vim.env.VIMRUNTIME .. "/queries/markdown/injections.scm")
    if f then
      vim.treesitter.query.set("markdown", "injections", f:read "*a")
      f:close()
    end
  end,
}
