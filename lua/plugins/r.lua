-- R IDE support: send code to an R console, object browser, help, Rmd/Quarto chunks
-- https://github.com/R-nvim/R.nvim
-- Requires the R package `languageserver` (install.packages("languageserver")) for LSP features;
-- R.nvim installs its own helper R package (nvimcom) automatically on first use.

---@type LazySpec
return {
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      config = {
        -- odin models: layout-only styler, and no lints whose advice odin rejects (lua/r_odin.lua)
        r_language_server = {
          handlers = {
            ["textDocument/publishDiagnostics"] = function(...) return require("r_odin").publish_diagnostics(...) end,
          },
          on_attach = function(client) require("r_odin").flag_format_requests(client) end,
        },
      },
      handlers = {
        -- `cmd` is set here, not in `config` above, because AstroNvim applies mason-lspconfig's own
        -- `cmd` just before calling this handler
        r_language_server = function(server)
          local script = vim.fn.stdpath "config" .. "/scripts/r_ls.R"
          local mason_pkg = vim.fn.stdpath "data" .. "/mason/packages/r-languageserver"
          vim.lsp.config(server, { cmd = { "R", "--no-echo", "-f", script, "--args", mason_pkg } })
          vim.lsp.enable(server)
        end,
      },
    },
  },
  {
    "R-nvim/R.nvim",
    lazy = false, -- R.nvim manages its own filetype-based activation
    config = function()
      require("r").setup {
        -- highlight roxygen comments; complete @tags, Rd keywords, and R code inside @examples
        roxygen_hl = true,
      }

      -- Roxygen (ESS-style): ,xr inserts a skeleton for the function at the cursor, or adds missing
      -- @param lines to its existing block (lua/r_roxygen.lua). <CR>/o/O on a #' line continue
      -- the block. Tag snippets live in luasnippets/r.lua.
      vim.api.nvim_create_user_command(
        "RRoxygen",
        function() require("r_roxygen").insert_or_update() end,
        { desc = "Insert/update roxygen block for the R function at the cursor" }
      )
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "r", "rmd", "quarto" },
        desc = "Roxygen keymap and #' continuation",
        callback = function(args)
          vim.keymap.set("n", "<LocalLeader>xr", "<Cmd>RRoxygen<CR>", {
            buffer = args.buf,
            desc = "Roxygen: insert/update block for function",
          })
          require("r_roxygen").continue_comments(args.buf)
        end,
      })
      -- Emacs/ESS-style whole-line comments ("## ") instead of Neovim's R default ("# ").
      -- Runs after ftplugin/r.vim so it wins; re-fires on every new R buffer.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "r",
        desc = "Use '##' for R line/block comments (gcc, gc, <Leader>/)",
        callback = function() vim.bo.commentstring = "## %s" end,
      })

      -- ESS-style smart underscore: `_` inserts ` <- ` in R code; pressing it again turns that back
      -- into a literal `_` (so `my__var` gives `my_var`). Inside strings and comments, and in the
      -- prose of Rmd/Quarto files, `_` is just `_`. R.nvim's own <M--> assign map is left as is.
      local function in_string_or_comment()
        local ok, parser = pcall(vim.treesitter.get_parser)
        if not ok or not parser then return false end
        parser:parse(true) -- the tree may be stale while typing
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local node = vim.treesitter.get_node { pos = { row - 1, math.max(col - 1, 0) }, ignore_injections = false }
        while node do
          local t = node:type()
          if t == "comment" or t:match "string" then return true end
          node = node:parent()
        end
        return false
      end

      local function smart_underscore()
        local col = vim.api.nvim_win_get_cursor(0)[2]
        local before = vim.api.nvim_get_current_line():sub(1, col)
        if before:sub(-4) == " <- " then return "<BS><BS><BS><BS>_" end
        if require("r.utils").get_lang() ~= "r" or in_string_or_comment() then return "_" end
        return " <- "
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "r", "rmd", "quarto" },
        desc = "Smart `_` inserts R assignment `<-`",
        callback = function(args)
          vim.keymap.set(
            "i",
            "_",
            smart_underscore,
            { buffer = args.buf, expr = true, desc = "Insert ` <- ` (twice: `_`)" }
          )
        end,
      })

      -- lintr: the R language server already lints the open buffer live (as you type and on save).
      -- These commands run lintr outside the LSP and load every lint into the quickfix list,
      -- which is handy for a whole-file overview or for linting every R file in a project.
      local function lint_to_qf(expr, arg, cwd, title)
        vim.notify(title .. " running…")
        vim.system({ "Rscript", "-e", expr, arg }, { cwd = cwd, text = true }, function(res)
          vim.schedule(function()
            local items = {}
            local odin, is_odin = require "r_odin", {}
            for line in ((res.stdout or "") .. (res.stderr or "")):gmatch "[^\n]+" do
              local file, lnum, col, kind, msg = line:match "^(.-):(%d+):(%d+): (%a+): (.*)$"
              if file then
                if file:sub(1, 1) ~= "/" then file = vim.fs.joinpath(cwd, file) end
                local types = { error = "E", warning = "W" }
                if is_odin[file] == nil then is_odin[file] = odin.is_odin_file(file) end
                if not (is_odin[file] and odin.hidden_linters[msg:match "^%[([%w_]+)%]"]) then
                  table.insert(items, {
                    filename = file,
                    lnum = tonumber(lnum),
                    col = tonumber(col),
                    type = types[kind] or "I",
                    text = kind .. ": " .. msg,
                  })
                end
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

      -- RStudio-style Ctrl+Enter: starts R if it is not running (,rf), otherwise sends the line and
      -- moves down (,d) or sends the selection (,sd). Alt+Enter sends the paragraph (,pd).
      -- Ctrl+Shift+Enter is the same, but a new console opens in a horizontal split (narrow windows).
      -- Needs `keybind = ctrl+enter=unbind` and `keybind = ctrl+shift+enter=unbind` in Ghostty.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "r", "rmd", "quarto", "rnoweb" },
        desc = "Ctrl/Alt+Enter send keys",
        callback = function(args)
          local function r_down(fn, horizontal)
            return function()
              if (vim.g.R_Nvim_status or 0) < 5 then
                -- R.nvim splits vertically only when rconsole_width fits; 0 forces a horizontal split
                local cfg = require("r.config").get_config()
                local width = cfg.rconsole_width
                if horizontal then cfg.rconsole_width = 0 end
                -- R.nvim returns to the script but leaves insert mode: restore window, cursor and mode
                local win, pos = vim.api.nvim_get_current_win(), vim.api.nvim_win_get_cursor(0)
                local insert = vim.api.nvim_get_mode().mode:sub(1, 1) == "i"
                require("r.run").start_R "R"
                -- the console opens from a timer (R_Nvim_status 6 once its window exists)
                local tries = 0
                local timer = assert(vim.uv.new_timer())
                timer:start(
                  20,
                  20,
                  vim.schedule_wrap(function()
                    -- several ticks can queue up while nvim is busy; only the first may finish
                    if timer:is_closing() then return end
                    tries = tries + 1
                    if (vim.g.R_Nvim_status or 0) < 6 and tries < 250 then return end
                    timer:stop()
                    timer:close()
                    cfg.rconsole_width = width
                    -- after R.nvim's own `stopinsert` has taken effect
                    vim.defer_fn(function()
                      if not vim.api.nvim_win_is_valid(win) then return end
                      vim.api.nvim_set_current_win(win)
                      pcall(vim.api.nvim_win_set_cursor, win, pos)
                      if insert then vim.cmd "startinsert" end
                    end, 50)
                  end)
                )
                return
              end
              -- console running but its window was closed: show it again, then send
              local ok, term = pcall(require, "r.term.builtin")
              if ok then require("console_show").ensure(term.get_buf_nr(), horizontal) end
              fn()
            end
          end
          local o = { buffer = args.buf }
          vim.keymap.set(
            { "n", "i" },
            "<C-CR>",
            r_down(function() require("r.send").line "move" end),
            vim.tbl_extend("force", o, { desc = "Start R / send line, move down" })
          )
          vim.keymap.set(
            "x",
            "<C-CR>",
            r_down(function() require("r.send").selection(true) end),
            vim.tbl_extend("force", o, { desc = "Start R / send selection, move down" })
          )
          vim.keymap.set(
            { "n", "i" },
            "<C-S-CR>",
            r_down(function() require("r.send").line "move" end, true),
            vim.tbl_extend("force", o, { desc = "Start R (horizontal split) / send line, move down" })
          )
          vim.keymap.set(
            "x",
            "<C-S-CR>",
            r_down(function() require("r.send").selection(true) end, true),
            vim.tbl_extend("force", o, { desc = "Start R (horizontal split) / send selection, move down" })
          )
          vim.keymap.set(
            { "n", "i" },
            "<M-CR>",
            r_down(function() require("r.send").paragraph(true) end),
            vim.tbl_extend("force", o, { desc = "Start R / send paragraph, move down" })
          )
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
  },
}
