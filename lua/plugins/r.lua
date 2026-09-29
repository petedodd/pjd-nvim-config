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

    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "r", "rmd", "quarto" },
      desc = "lintr keymaps",
      callback = function(args)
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
