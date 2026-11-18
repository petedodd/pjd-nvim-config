-- Compiled languages: local extras on top of astrocommunity.pack.cpp / pack.rust / pack.cmake
-- (imported in lua/community.lua).
--   * Fortran (no community pack): fortls LSP, treesitter parser, fprettify formatter (manual <Leader>lf)
--   * gdb (system, needs gdb >= 14 for its built-in DAP mode) as a debug adapter for C, C++ and Fortran,
--     alongside the codelldb configs that mason-nvim-dap adds for C/C++/Rust
--   * No format-on-save for C, C++ or Fortran, so opening an existing codebase does not reformat every
--     file you touch. Rust keeps it (rustfmt is the universal convention). Format by hand with <Leader>lf.

---@type LazySpec
return {
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      servers = { "fortls" }, -- installed by mason-tool-installer, so enable it explicitly
      formatting = {
        format_on_save = { ignore_filetypes = { "c", "cpp", "fortran" } },
      },
      config = {
        fortls = {
          single_file_support = true, -- default needs a .fortls file or a git repo as project root
          cmd = {
            "fortls",
            "--notify_init",
            "--hover_signature",
            "--hover_language=fortran",
            "--use_signature_help",
            "--lowercase_intrinsics",
          },
        },
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
        "fortls",
        "fprettify",
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, { "fortran", "make" })
    end,
  },
  {
    "nvimtools/none-ls.nvim",
    opts = function(_, opts)
      local nls = require "null-ls"
      opts.sources = require("astrocore").list_insert_unique(opts.sources, {
        nls.builtins.formatting.fprettify.with { extra_args = { "--indent", "2" } },
      })
    end,
  },
  {
    -- rustaceanvim starts rust-analyzer itself; route it through AstroLSP's on_attach so it gets the
    -- usual LSP keymaps and rustfmt format-on-save
    "mrcjkb/rustaceanvim",
    optional = true,
    opts = function(_, opts)
      opts.server = opts.server or {}
      local prev = opts.server.on_attach
      opts.server.on_attach = function(client, bufnr)
        if prev then prev(client, bufnr) end
        require("astrolsp").on_attach(client, bufnr)
      end
    end,
  },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    config = function(...)
      require "astronvim.plugins.configs.nvim-dap"(...) -- keep AstroNvim's own setup (signs etc.)
      local dap = require "dap"
      dap.adapters.gdb = {
        type = "executable",
        command = "gdb",
        args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
      }
      local function gdb_configs()
        return {
          {
            name = "GDB: Launch",
            type = "gdb",
            request = "launch",
            program = function() return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file") end,
            cwd = "${workspaceFolder}",
            stopAtBeginningOfMainSubprogram = false,
          },
          {
            name = "GDB: Launch (args)",
            type = "gdb",
            request = "launch",
            program = function() return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file") end,
            args = function() return vim.split(vim.fn.input "Args: ", " +", { trimempty = true }) end,
            cwd = "${workspaceFolder}",
          },
        }
      end
      for _, ft in ipairs { "c", "cpp", "fortran" } do
        dap.configurations[ft] = dap.configurations[ft] or {}
        vim.list_extend(dap.configurations[ft], gdb_configs())
      end
    end,
  },
}
