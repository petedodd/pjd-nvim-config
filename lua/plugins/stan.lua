-- Stan: syntax highlighting (stan-vim) + stan-language-server (diagnostics from the bundled stanc3
-- compiler as you type, completion, hover, rename, formatting). The server is installed by Mason.
-- https://github.com/eigenfoo/stan-vim
-- https://github.com/tomatitito/stan-language-server

-- Workaround: Mason's stan-language-server-bin ships an ES-module cli.js without "type": "module",
-- which Node < 22 runs as CommonJS and crashes. Running it through a symlink ending in .mjs (with
-- --preserve-symlinks-main so Node keeps the .mjs name) makes Node load it as ESM. The symlink
-- points into the Mason package, so Mason updates are picked up automatically.
local cli = vim.fn.stdpath "data"
  .. "/mason/packages/stan-language-server/node_modules/stan-language-server-bin/bin/cli.js"
local mjs = vim.fn.stdpath "data" .. "/stan-language-server/cli.mjs"
if not vim.uv.fs_lstat(mjs) then
  vim.fn.mkdir(vim.fs.dirname(mjs), "p")
  vim.uv.fs_symlink(cli, mjs)
end

---@type LazySpec
return {
  {
    "eigenfoo/stan-vim",
    ft = "stan",
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      -- Mason installs stan-language-server with npm; skip it (rather than error at every start-up)
      -- on machines without Node.js.
      if vim.fn.executable "npm" == 0 then return end
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, { "stan-language-server" })
    end,
  },
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      servers = { "stan_ls" },
      config = {
        stan_ls = {
          cmd = { "node", "--preserve-symlinks-main", mjs, "--stdio" },
          filetypes = { "stan" },
          -- astrolsp registers this through the legacy lspconfig framework (native_lsp_config = false),
          -- which uses root_dir / single_file_support rather than root_markers.
          root_dir = function(fname) return vim.fs.root(fname, ".git") end,
          single_file_support = true,
        },
      },
      -- The server can reformat (stanc --auto-format); don't do it on every save, use <Leader>lf.
      formatting = { format_on_save = { ignore_filetypes = { "stan" } } },
    },
  },
}
