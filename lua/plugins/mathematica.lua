-- Mathematica / Wolfram Language (filetype "mma")
--
-- * Files: .wl and .nb are mma by Neovim's default; .wls (Wolfram scripts) is added here.
-- * .m files are MATLAB/Octave by default. Neovim already opens a .m file as Mathematica when its
--   first comment is `(* ... *)`. To choose by hand, `:MFiletype mma` / `:MFiletype matlab` switches
--   the current buffer and makes that the default for .m files for the rest of the session;
--   `:MFiletype auto` goes back to guessing. For good: set M_FILETYPE below to "mma".
--   One file: a modeline, e.g. `(* vim: set ft=mma: *)` on the last line.
-- * Language server: Wolfram's LSPServer paclet, shipped with Mathematica 13+ (the server behind
--   the VS Code extension): diagnostics from CodeInspector, hover, completion, go to definition,
--   formatting (<Leader>lf, not on save). Started with WolframKernel, so it uses a kernel licence
--   while a Mathematica buffer is open. Only set up when WolframKernel is on PATH.
--   Its semantic tokens are switched off (Neovim's client errors on its reply; highlighting comes
--   from Vim's mma syntax instead), and "Suspicious use of session symbol" warnings are dropped:
--   CodeInspector gives one for every Print, Plot etc. outside a package.
-- * The REPL keys (,l ,d Ctrl+Enter ...) are in lua/plugins/repl.lua.

local M_FILETYPE = nil -- nil: guess from the contents (MATLAB unless it looks like Mathematica)

if M_FILETYPE then vim.g.filetype_m = M_FILETYPE end

vim.api.nvim_create_user_command("MFiletype", function(opts)
  local ft = opts.args
  if ft == "" then
    return vim.notify(
      ("This buffer: %s; .m default: %s"):format(vim.bo.filetype, vim.g.filetype_m or "auto (MATLAB unless `(*`)")
    )
  end
  if ft == "mathematica" or ft == "wolfram" then ft = "mma" end
  if ft == "auto" then
    vim.g.filetype_m = nil
    if vim.fn.expand "%:e" == "m" then
      vim.bo.filetype = vim.filetype.match { buf = 0 } or "matlab"
    end
  else
    vim.g.filetype_m = ft
    vim.bo.filetype = ft
  end
end, {
  nargs = "?",
  complete = function() return { "mma", "matlab", "octave", "auto" } end,
  desc = "Set the filetype for .m files (mma = Mathematica, matlab, octave, auto)",
})

local servers = {}
if vim.fn.executable "WolframKernel" == 1 then servers = { "wolfram_lsp" } end

---@type LazySpec
return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = { filetypes = { extension = { wls = "mma" } } },
  },
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      servers = servers,
      config = {
        wolfram_lsp = {
          cmd = {
            "WolframKernel",
            "-noinit",
            "-noprompt",
            "-nopaclet",
            "-nostartuppaclets",
            "-noicon",
            "-run",
            'Needs["LSPServer`"];LSPServer`StartServer[]',
          },
          filetypes = { "mma" },
          -- astrolsp uses the legacy lspconfig framework here (see stan.lua): root_dir, not root_markers
          root_dir = function(fname) return vim.fs.root(fname, ".git") end,
          single_file_support = true,
          on_init = function(client) client.server_capabilities.semanticTokensProvider = nil end,
          handlers = {
            ["textDocument/publishDiagnostics"] = function(err, result, ctx, cfg)
              if result and result.diagnostics then
                result.diagnostics = vim.tbl_filter(
                  function(d) return not d.message:find("session symbol", 1, true) end,
                  result.diagnostics
                )
              end
              return vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx, cfg)
            end,
          },
        },
      },
      -- The server can reformat (CodeFormatter); not on every save, use <Leader>lf.
      formatting = { format_on_save = { ignore_filetypes = { "mma" } } },
    },
  },
}
