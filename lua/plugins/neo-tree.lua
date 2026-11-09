-- Neo-tree (file explorer) extras on top of AstroNvim's defaults.
-- <Leader>o was AstroNvim's "explorer focus" key but Org mode now owns it, so focus moves to <Leader>E.

---@type LazySpec
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      window = {
        mappings = {
          Z = "expand_all_nodes", -- z (default) collapses everything
        },
      },
    },
  },
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = {
          ["<Leader>E"] = {
            function()
              if vim.bo.filetype == "neo-tree" then
                vim.cmd.wincmd "p"
              else
                vim.cmd.Neotree "focus"
              end
            end,
            desc = "Explorer focus (toggle with file)",
          },
          ["<Leader>ge"] = { "<Cmd>Neotree float git_status<CR>", desc = "Git status explorer (float)" },
          ["<Leader>be"] = { "<Cmd>Neotree float buffers<CR>", desc = "Buffers explorer (float)" },
        },
      },
    },
  },
}
