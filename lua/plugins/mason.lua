-- Customize Mason

---@type LazySpec
return {
  -- use mason-tool-installer for automatically installing Mason packages
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    -- overrides `require("mason-tool-installer").setup(...)`
    opts = function(_, opts)
      -- Only insert new packages, do not replace the ones added by community packs
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
        -- install language servers
        "lua-language-server",
        "r-languageserver",

        -- install formatters
        "stylua",

        -- install debuggers
        "debugpy",

        -- install any other package
        "tree-sitter-cli",
      })
    end,
  },
}
