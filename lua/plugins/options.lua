-- Vim options (merged into AstroCore's defaults)

-- nvim 0.13 deprecated vim.lsp.codelens.refresh (warns on every LSP attach);
-- AstroNvim/astrolsp still call it. Route it to the replacement, silently.
if vim.fn.has "nvim-0.13" == 1 then
  vim.lsp.codelens.refresh = function(opts)
    vim.lsp.codelens.enable(true, { bufnr = opts and opts.bufnr })
  end
end

---@type LazySpec
return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      options = {
        opt = {
          wrap = true, -- soft-wrap long lines (AstroNvim defaults to nowrap)
          linebreak = true, -- wrap at word boundaries rather than mid-word
          -- The // form names swap files after the full path. The encrypted home
          -- (ecryptfs) caps file names at 143 bytes, so deep paths fail with E303.
          -- Fall back to the same directory without //, which uses just the file name.
          directory = vim.fn.stdpath "state" .. "/swap//," .. vim.fn.stdpath "state" .. "/swap",
          -- Override AstroNvim's diffopt: it list_extends vim.opt.diffopt:get(),
          -- which nvim 0.13 returns as a key/value map, giving a mixed table that
          -- crashes astrocore setup ("Cannot convert given Lua table"). Use a
          -- plain string instead (built-in default + histogram + linematch:60).
          diffopt = (vim.o.diffopt:gsub(",?linematch:%d+", "")) .. ",algorithm:histogram,linematch:60",
        },
      },
      autocmds = {
        -- Undo files are also named after the full path, with no short-name
        -- fallback. If the name is too long for the filesystem, say so clearly
        -- and turn off saved undo for that buffer, instead of a cryptic E828.
        undofile_path_length = {
          {
            event = "BufWritePre",
            desc = "Explain when a path is too long for an undo file",
            callback = function(args)
              if not vim.bo[args.buf].undofile then return end
              local undo = vim.fn.undofile(vim.api.nvim_buf_get_name(args.buf))
              local _, _, code = vim.uv.fs_stat(undo)
              if code ~= "ENAMETOOLONG" then return end
              vim.bo[args.buf].undofile = false
              vim.notify(
                ("File path too long to save undo history (undo file name would be %d bytes).\n"):format(
                  #vim.fs.basename(undo)
                ) .. "The file itself saves normally; undo works until you close it.",
                vim.log.levels.WARN
              )
            end,
          },
        },
      },
      mappings = {
        n = {
          -- Plain :w fails on an unnamed buffer (e.g. from <Leader>n), so there
          -- pre-fill the command line with ":w " and let the user type a name.
          ["<Leader>w"] = {
            function()
              if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) == "" then return ":<C-u>w " end
              return "<Cmd>w<CR>"
            end,
            expr = true,
            desc = "Save (asks for a name if new)",
          },
        },
      },
    },
  },
  {
    -- AstroNvim sets diagnostics.jump = { float = true }, deprecated in nvim
    -- 0.13 (warning at every startup). Replace with the equivalent on_jump.
    -- A function is needed: a table opts would deep-merge and keep `float`.
    "AstroNvim/astrocore",
    opts = function(_, opts)
      if vim.fn.has "nvim-0.13" == 1 and opts.diagnostics then
        opts.diagnostics.jump = {
          on_jump = function(_, bufnr)
            vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false }
          end,
        }
      end
    end,
  },
}
