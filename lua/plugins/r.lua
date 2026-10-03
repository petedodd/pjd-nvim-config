-- R IDE support: send code to an R console, object browser, help, Rmd/Quarto chunks
-- https://github.com/R-nvim/R.nvim
-- Requires the R package `languageserver` (install.packages("languageserver")) for LSP features;
-- R.nvim installs its own helper R package (nvimcom) automatically on first use.

---@type LazySpec
return {
  "R-nvim/R.nvim",
  lazy = false, -- R.nvim manages its own filetype-based activation
  config = function()
    require("r").setup {}
    -- Emacs/ESS-style whole-line comments ("## ") instead of Neovim's R default ("# ").
    -- Runs after ftplugin/r.vim so it wins; re-fires on every new R buffer.
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "r",
      desc = "Use '##' for R line/block comments (gcc, gc, <Leader>/)",
      callback = function() vim.bo.commentstring = "## %s" end,
    })

    -- lintr: the R language server already lints the open buffer live (as you type and on save).
    -- These commands run lintr outside the LSP and load every lint into the quickfix list,
    -- which is handy for a whole-file overview or for linting every R file in a project.
    local function lint_to_qf(expr, arg, cwd, title)
      vim.notify(title .. " running…")
      vim.system({ "Rscript", "-e", expr, arg }, { cwd = cwd, text = true }, function(res)
        vim.schedule(function()
          local items = {}
          for line in ((res.stdout or "") .. (res.stderr or "")):gmatch "[^\n]+" do
            local file, lnum, col, kind, msg = line:match "^(.-):(%d+):(%d+): (%a+): (.*)$"
            if file then
              if file:sub(1, 1) ~= "/" then file = vim.fs.joinpath(cwd, file) end
              local types = { error = "E", warning = "W" }
              table.insert(items, {
                filename = file,
                lnum = tonumber(lnum),
                col = tonumber(col),
                type = types[kind] or "I",
                text = kind .. ": " .. msg,
              })
            end
          end
          if res.code ~= 0 and #items == 0 then
            vim.notify(title .. " failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
            return
          end
          vim.fn.setqflist({}, " ", { title = title, items = items })
          if #items == 0 then
            vim.notify(title .. ": no lints found")
          else
            vim.cmd "botright copen"
          end
        end)
      end)
    end

    vim.api.nvim_create_user_command("RLintFile", function()
      local file = vim.api.nvim_buf_get_name(0)
      if vim.bo.modified then vim.cmd "write" end
      lint_to_qf("lintr::lint(commandArgs(TRUE)[1])", file, vim.fs.dirname(file), "lintr (file)")
    end, { desc = "Lint current R file with lintr into quickfix" })

    vim.api.nvim_create_user_command("RLintProject", function()
      local root = vim.fs.root(0, { ".lintr", "DESCRIPTION", ".git" }) or vim.fn.getcwd()
      lint_to_qf("lintr::lint_dir(commandArgs(TRUE)[1])", root, root, "lintr (project)")
    end, { desc = "Lint all R files in the project with lintr into quickfix" })

    -- ESS-style "tidy as you go": when leaving insert mode after editing, restyle the paragraph
    -- around the cursor with styler (via the language server's range formatting), which fixes
    -- most spacing/indentation lints. Toggle with ,Lt. Incomplete code is left untouched.
    vim.g.r_tidy_on_insert_leave = true
    local function para_range(buf)
      local row = vim.api.nvim_win_get_cursor(0)[1]
      local last = vim.api.nvim_buf_line_count(buf)
      local function blank(l) return vim.fn.getline(l):match "^%s*$" ~= nil end
      if blank(row) then return nil end
      local s, e = row, row
      while s > 1 and not blank(s - 1) do
        s = s - 1
      end
      while e < last and not blank(e + 1) do
        e = e + 1
      end
      return { start = { s, 0 }, ["end"] = { e, #vim.fn.getline(e) } }
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "r",
      desc = "Restyle R paragraph on InsertLeave",
      callback = function(args)
        local tick
        vim.api.nvim_create_autocmd("InsertEnter", {
          buffer = args.buf,
          callback = function() tick = vim.b[args.buf].changedtick end,
        })
        vim.api.nvim_create_autocmd("InsertLeave", {
          buffer = args.buf,
          callback = function()
            if not vim.g.r_tidy_on_insert_leave or vim.b[args.buf].changedtick == tick then return end
            local range = para_range(args.buf)
            local clients = vim.lsp.get_clients { bufnr = args.buf, method = "textDocument/rangeFormatting" }
            if not range or #clients == 0 then return end
            vim.lsp.buf.format { bufnr = args.buf, range = range, timeout_ms = 1000 }
          end,
        })
      end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "r", "rmd", "quarto" },
      desc = "lintr keymaps",
      callback = function(args)
        vim.keymap.set("n", "<LocalLeader>Lt", function()
          vim.g.r_tidy_on_insert_leave = not vim.g.r_tidy_on_insert_leave
          vim.notify("R tidy on leaving insert: " .. (vim.g.r_tidy_on_insert_leave and "on" or "off"))
        end, { buffer = args.buf, desc = "Toggle styler on leaving insert mode" })
        vim.keymap.set({ "n", "x" }, "<LocalLeader>Ls", function()
          -- in visual mode vim.lsp.buf.format uses the selection when range is nil
          local visual = vim.fn.mode():match "[vV]" ~= nil
          local range = not visual and para_range(args.buf) or nil
          if not visual and not range then return vim.notify "Not in a paragraph" end
          vim.lsp.buf.format { bufnr = args.buf, range = range, timeout_ms = 2000 }
        end, { buffer = args.buf, desc = "styler: restyle paragraph / selection" })
        vim.keymap.set("n", "<LocalLeader>Lf", "<Cmd>RLintFile<CR>", { buffer = args.buf, desc = "lintr: lint file" })
        vim.keymap.set(
          "n",
          "<LocalLeader>Lp",
          "<Cmd>RLintProject<CR>",
          { buffer = args.buf, desc = "lintr: lint project" }
        )
      end,
    })
  end,
}
