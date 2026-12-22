-- Python / Julia / MATLAB / Stata / gnuplot / Lua / Ruby / JavaScript / Mathematica / Lisp REPL: send code from the buffer to a console, with the
-- same `,` keys as R.nvim. https://github.com/Vigemus/iron.nvim
-- Python uses IPython when it is on PATH (e.g. installed in the venv picked with <Leader>lv),
-- otherwise plain python3. "Chunks" are `# %%` cells (Spyder / VS Code / Jupytext convention);
-- MATLAB uses its own `%%` cells, Stata `* %%` or `// %%`.
-- MATLAB falls back to Octave when matlab is not on PATH. Stata runs console Stata (stata-mp/se/stata)
-- and sends code via a temporary file with `include`, so `///` continuations, #delimit and loops
-- work and locals persist between sends.
-- Lua uses lua5.4/lua/luajit when installed, else scripts/lua_repl.lua on Neovim's own LuaJIT.
-- Ruby uses irb, JavaScript node. Their cells are `-- %%` (Lua) and `# %%` / `// %%`.
-- Mathematica (filetype mma: .wl, .wls, and .m when switched with :MFiletype) uses the `wolfram`
-- text console; cells are `(* %% *)`. "octave" is the filetype Neovim gives .m files that use `#`
-- comments; it gets the same console as MATLAB.
-- Lisp: .el files have filetype "lisp" here (lua/plugins/filetypes.lua), like Common Lisp, so the
-- console is chosen per buffer: Emacs Lisp files (.el, .emacs, Emacs mode line) get "elisp", a small
-- REPL in `emacs --batch` (scripts/elisp_repl.el); the rest get Common Lisp (sbcl, else clisp/ecl).
-- SBCL prints errors and returns to the prompt instead of entering its debugger. Cells: `;; %%`.

local fts =
  { "python", "julia", "matlab", "octave", "stata", "gnuplot", "lua", "ruby", "javascript", "mma", "lisp" }

-- R-style ",rh"/",rp"/... object commands: format string applied to the word under the cursor
local inspect = {
  python = { h = "help(%s)", p = "print(%s)", n = "dir(%s)", t = "type(%s)", l = "%%whos", s = "%s.describe()" },
  julia = {
    h = "@doc %s",
    p = "display(%s)",
    n = "propertynames(%s)",
    t = "typeof(%s)",
    l = "varinfo()",
    s = "summary(%s)",
  },
  matlab = { h = "help %s", p = "disp(%s)", n = "fieldnames(%s)", t = "class(%s)", l = "whos", s = "summary(%s)" },
  stata = {
    h = "help %s",
    p = "list %s in 1/20",
    n = "describe %s",
    t = "codebook %s, compact",
    l = "describe",
    s = "summarize %s",
  },
  gnuplot = { h = "help %s", p = "print %s", n = "show %s", l = "show variables" },
  -- plain Lua has no help; print/type are wrapped so luajit (which does not echo) shows them too
  lua = {
    p = "print(vim and vim.inspect(%s) or %s)",
    n = "for k in pairs(%s) do print(k) end",
    t = "print(type(%s))",
    l = "for k in pairs(_G) do print(k) end",
  },
  -- irb commands: show_doc needs the ri docs (Debian: ruby-doc / `gem rdoc --all`), ls lists
  -- methods and variables
  ruby = { h = "show_doc %s", p = "pp %s", n = "ls %s", t = "%s.class", l = "ls" },
  lisp = {
    h = "(documentation '%s 'function)",
    p = "(print %s)",
    n = "(apropos \"%s\")",
    t = "(type-of %s)",
    s = "(describe '%s)",
    l = "(let (r) (do-symbols (s *package*) (when (eq (symbol-package s) *package*) (push s r))) r)",
  },
  elisp = {
    h = "(or (documentation '%s) (documentation-property '%s 'variable-documentation))",
    p = "%s",
    n = "(apropos-internal \"%s\")",
    t = "(type-of %s)",
    s = "(symbol-function '%s)",
  },
  mma = {
    h = "?%s",
    p = "Print[%s]",
    n = "Keys[%s]",
    t = "Head[%s]",
    s = "Dimensions[%s]",
    l = 'Names["Global`*"]',
  },
  javascript = {
    p = "console.dir(%s, { depth: null })",
    n = "Object.keys(%s)",
    t = "typeof %s",
    l = "Object.keys(globalThis)",
    s = "console.table(%s)",
  },
}

inspect.octave = inspect.matlab

local function python_repl()
  -- Debian/Ubuntu's python3-ipython only installs `ipython3`; a venv's `ipython` comes first on PATH
  for _, exe in ipairs { "ipython", "ipython3" } do
    if vim.fn.executable(exe) == 1 then
      vim.g.iron_python_is_ipython = true
      -- --no-autoindent: pasted code is already indented
      return { exe, "--no-autoindent", "--no-confirm-exit" }
    end
  end
  vim.g.iron_python_is_ipython = false
  -- Python 3.13+'s new REPL auto-indents typed lines, so sent blocks get indented twice
  -- (IndentationError); the basic REPL takes them as they are.
  return { "env", "PYTHON_BASIC_REPL=1", vim.fn.executable "python3" == 1 and "python3" or "python" }
end

local function first_exe(cands)
  for _, c in ipairs(cands) do
    if vim.fn.executable(c[1]) == 1 then return c end
  end
  return cands[#cands]
end

local function matlab_repl()
  -- Octave saves `octave-workspace` in the current folder when it is killed (e.g. quitting Neovim
  -- with the console open); turn that off, then stay interactive (--persist).
  local no_dump = "crash_dumps_octave_core(false); sighup_dumps_octave_core(false);"
    .. " sigterm_dumps_octave_core(false); sigquit_dumps_octave_core(false);"
  return first_exe {
    { "matlab", "-nodesktop", "-nosplash" },
    { "octave", "--no-gui", "--quiet", "--persist", "--eval", no_dump },
  }
end

local function lua_repl()
  for _, exe in ipairs { "lua5.4", "lua", "luajit", "lua5.3", "lua5.1" } do
    if vim.fn.executable(exe) == 1 then return { exe } end
  end
  return { vim.v.progpath, "-l", vim.fn.stdpath "config" .. "/scripts/lua_repl.lua" }
end

-- Each send is its own chunk in a Lua REPL, so a top-level `local x = 1` or `local function f`
-- is gone by the next send. Drop `local` from unindented lines so they become globals and stay
-- usable in the console (the file itself is unchanged).
local function lua_format(lines)
  local new = {}
  for i, l in ipairs(lines) do
    new[i] = l:gsub("^local%s+", "")
  end
  if #new > 0 then new[#new] = new[#new] .. "\r" end
  return new
end

-- SBCL: on an error print it and abort to the prompt (no debugger), so a beginner is not stuck in it
local sbcl_no_debugger = "(setf sb-ext:*invoke-debugger-hook* (lambda (c h) (declare (ignore h))"
  .. ' (format *error-output* "~&Error: ~a~%" c) (abort)))'
local function lisp_repl()
  return first_exe {
    { "sbcl", "--noinform", "--eval", sbcl_no_debugger },
    { "clisp", "-q" },
    { "ecl", "-q" },
  }
end

local function elisp_repl()
  -- /usr/bin/emacs etc.: `emacs` itself, not a shell alias for emacsclient
  return { vim.fn.exepath "emacs", "-Q", "--batch", "-l", vim.fn.stdpath "config" .. "/scripts/elisp_repl.el" }
end

-- Which console a buffer uses: its filetype, except Emacs Lisp files (filetype lisp) use "elisp"
local function is_elisp(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name:match "%.el$" or name:match "/%.emacs$" or name:match "/%.spacemacs$" or name:match "/Cask$" then
    return true
  end
  local first = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or ""
  return first:match "%-%*%-.*[Ee]macs%-[Ll]isp" ~= nil
end
local function repl_ft(buf)
  buf = buf or 0
  local ft = vim.bo[buf].filetype
  if ft == "lisp" and is_elisp(buf) then return "elisp" end
  return ft
end

local function mma_repl() return first_exe { { "wolfram" }, { "math" }, { "WolframKernel" } } end

local function stata_repl()
  return first_exe { { "stata-mp", "-q" }, { "stata-se", "-q" }, { "stata", "-q" } }
end

-- Console Stata does not understand `///` or #delimit when typed, so write the lines to a do-file
-- and `include` it (unlike `do`, include runs in the caller's scope, so locals survive).
local stata_tmp = vim.fn.tempname() .. ".do"
local function stata_format(lines)
  vim.fn.writefile(lines, stata_tmp)
  return { ('include "%s"'):format(stata_tmp), "" }
end

---@type LazySpec
return {
  "Vigemus/iron.nvim",
  ft = fts,
  cmd = { "IronRepl", "IronRestart", "IronFocus", "IronHide" },
  config = function()
    local iron = require "iron.core"
    local common = require "iron.fts.common"
    iron.setup {
      config = {
        scratch_repl = true,
        repl_definition = {
          python = {
            command = python_repl,
            format = common.bracketed_paste_python,
            block_dividers = { "# %%", "#%%" },
          },
          julia = {
            command = { "julia", "--banner=no" },
            format = common.bracketed_paste,
            block_dividers = { "# %%", "#%%", "##" },
          },
          matlab = {
            command = matlab_repl,
            block_dividers = { "%%" },
          },
          octave = {
            command = matlab_repl,
            block_dividers = { "%%" },
          },
          lisp = {
            command = lisp_repl,
            block_dividers = { ";; %%", ";;%%" },
          },
          elisp = {
            command = elisp_repl,
            block_dividers = { ";; %%", ";;%%" },
          },
          mma = {
            -- the console reads on until an expression is complete, so plain lines are enough
            command = mma_repl,
            block_dividers = { "(* %%" },
          },
          stata = {
            command = stata_repl,
            format = stata_format,
            block_dividers = { "* %%", "// %%" },
          },
          gnuplot = {
            command = { "gnuplot" },
            block_dividers = { "# %%", "#%%" },
          },
          lua = {
            command = lua_repl,
            format = lua_format,
            block_dividers = { "-- %%", "--%%" },
          },
          ruby = {
            -- no autocomplete popups (they can swallow sent keys), no pager (it would block later sends)
            command = function()
              if vim.fn.executable "irb" == 0 then
                vim.notify(
                  "irb not found: the Ruby console needs it (Arch: `sudo pacman -S ruby-irb`; elsewhere `gem install irb`).",
                  vim.log.levels.ERROR,
                  { title = "Ruby REPL" }
                )
              end
              return { "irb", "--noautocomplete", "--no-pager" }
            end,
            format = common.bracketed_paste,
            block_dividers = { "# %%", "#%%" },
          },
          javascript = {
            -- several lines go through node's .editor mode (ended with Ctrl-D), so a block or a
            -- method chain spread over lines is run as one piece
            command = { "node" },
            open = ".editor\n",
            close = "\04",
            block_dividers = { "// %%", "//%%" },
          },
        },
        repl_open_cmd = require("iron.view").split.vertical.botright(0.4),
      },
      keymaps = {}, -- set buffer-locally below so they only exist in python/julia buffers
      highlight = { italic = true },
      ignore_blank_lines = true,
    }

    -- iron picks a buffer's console through ll.get_buffer_ft; route Emacs Lisp buffers to "elisp"
    local ll = require "iron.lowlevel"
    local get_buffer_ft = ll.get_buffer_ft
    ll.get_buffer_ft = function(bufnr)
      local ft = repl_ft(bufnr)
      if ft == "elisp" then return ft end
      return get_buffer_ft(bufnr)
    end

    local function send(lines) iron.send(repl_ft(), lines) end
    local function lines(s, e) return vim.api.nvim_buf_get_lines(0, s - 1, e, false) end
    local function blank(l) return vim.fn.getline(l):match "^%s*$" ~= nil end
    local function goto_next_nonblank(l)
      local last = vim.api.nvim_buf_line_count(0)
      while l <= last and blank(l) do
        l = l + 1
      end
      vim.api.nvim_win_set_cursor(0, { math.min(l, last), 0 })
    end

    local function send_line(move)
      local row = vim.fn.line "."
      send(lines(row, row))
      if move then goto_next_nonblank(row + 1) end
    end

    -- Like R.nvim's line send (RStudio Ctrl+Enter): send the whole statement under the cursor
    -- (a `for`/`def`/`if` block, a call spread over several lines), found with treesitter by
    -- walking up until the parent is the file or a block. Falls back to the single line.
    -- (`source`: Common Lisp, also used for .el files, so Ctrl+Enter sends the whole top-level form)
    local roots = { module = true, source_file = true, program = true, chunk = true, block = true, source = true }
    -- bodies in other grammars, so a line inside a function/loop is sent on its own
    local body_roots = {
      javascript = { statement_block = true, class_body = true },
      ruby = { body_statement = true, block_body = true, ["then"] = true, ["else"] = true, ["do"] = true },
    }
    -- Mathematica has no treesitter parser: extend the statement down while brackets are still
    -- open or the line ends with an operator (`:=`, `+`, `,`, `->`, ...). Strings and (* *)
    -- comments are skipped.
    local function mma_statement_end(row, last)
      local depth, in_str, in_cmt = 0, false, 0
      local e = row
      while true do
        local line = vim.fn.getline(e)
        local i = 1
        while i <= #line do
          local c, two = line:sub(i, i), line:sub(i, i + 1)
          if in_cmt > 0 then
            if two == "*)" then in_cmt, i = in_cmt - 1, i + 1 elseif two == "(*" then in_cmt, i = in_cmt + 1, i + 1 end
          elseif in_str then
            if c == "\\" then i = i + 1 elseif c == '"' then in_str = false end
          elseif two == "(*" then
            in_cmt, i = 1, i + 1
          elseif c == '"' then
            in_str = true
          elseif c:match "[%[{(]" then
            depth = depth + 1
          elseif c:match "[%]})]" then
            depth = depth - 1
          end
          i = i + 1
        end
        local code = line:gsub("%(%*.-%*%)", ""):gsub("%s+$", "")
        local open = depth > 0 or in_str or in_cmt > 0 or code:match "[-=+*/,^&|<>@:~]$"
        if not open or e >= last then return e end
        e = e + 1
      end
    end

    local function send_statement(move)
      local row = vim.fn.line "."
      local last = vim.api.nvim_buf_line_count(0)
      while row < last and blank(row) do
        row = row + 1
      end
      if vim.bo.filetype == "mma" then
        local e = mma_statement_end(row, last)
        send(lines(row, e))
        if move then goto_next_nonblank(e + 1) end
        return
      end
      local s, e = row, row
      local ok, parser = pcall(vim.treesitter.get_parser, 0)
      if ok and parser then
        parser:parse()
        local col = (vim.fn.getline(row):find "%S" or 1) - 1
        local node = vim.treesitter.get_node { bufnr = 0, pos = { row - 1, col } }
        local extra = body_roots[vim.bo.filetype] or {}
        local function is_root(n) return roots[n:type()] or extra[n:type()] end
        while node and not is_root(node) do
          local parent = node:parent()
          if not parent or is_root(parent) then
            local sr, _, er, ec = node:range()
            s, e = sr + 1, (ec == 0 and er > sr) and er or er + 1
            break
          end
          node = parent
        end
      end
      send(lines(s, e))
      if move then goto_next_nonblank(e + 1) end
    end

    local function send_paragraph(move)
      local row, last = vim.fn.line ".", vim.api.nvim_buf_line_count(0)
      if blank(row) then return end
      local s, e = row, row
      while s > 1 and not blank(s - 1) do
        s = s - 1
      end
      while e < last and not blank(e + 1) do
        e = e + 1
      end
      send(lines(s, e))
      if move then goto_next_nonblank(e + 1) end
    end

    -- The "function" is the outermost enclosing def/class/function (treesitter; Python, Julia,
    -- MATLAB, Lua, Ruby, JavaScript)
    local fn_types = {
      lisp = { defun = true },
      lua = { function_declaration = true, function_definition = true },
      ruby = { method = true, singleton_method = true, class = true, module = true },
      javascript = {
        function_declaration = true,
        generator_function_declaration = true,
        class_declaration = true,
        function_expression = true,
        arrow_function = true,
      },
    }
    local function send_function(move)
      local ok, node = pcall(vim.treesitter.get_node)
      node = ok and node or nil
      local types = fn_types[vim.bo.filetype]
      local target
      while node do
        local t = node:type()
        if types then
          if types[t] then target = node end
        elseif t:match "function_definition" or t:match "class_definition" or t == "decorated_definition" then
          target = node
        end
        node = node:parent()
      end
      if not target then return vim.notify("Not inside a function", vim.log.levels.WARN) end
      -- `local f = function() ... end` / `const f = () => {...}`: send the whole top-level statement
      if types then
        while target:parent() and not roots[target:parent():type()] do
          target = target:parent()
        end
      end
      local s, _, e = target:range()
      send(lines(s + 1, e + 1))
      if move then goto_next_nonblank(e + 2) end
    end

    local function word_cmd(key)
      local fmt = inspect[repl_ft()][key]
      if vim.bo.filetype == "python" and key == "l" and vim.g.iron_python_is_ipython == false then
        fmt = "print(sorted(k for k in dir() if not k.startswith('_')))" -- %whos is IPython-only
      end
      if not fmt then return vim.notify("No such command for " .. vim.bo.filetype, vim.log.levels.WARN) end
      send { (fmt:gsub("%%s", vim.fn.expand "<cword>")) }
    end

    -- Keep the cursor (and insert mode) in the script. repl_for already returns to the script
    -- window, but restore explicitly in case the terminal or its autocmds moved anything.
    -- horizontal: open this console in a horizontal split (Ctrl+Shift+Enter) instead of the
    -- default vertical one, for narrow windows.
    local function start_repl(horizontal)
      local win, pos = vim.api.nvim_get_current_win(), vim.api.nvim_win_get_cursor(0)
      local insert = vim.api.nvim_get_mode().mode:sub(1, 1) == "i"
      local state = require "iron.state"
      local open_cmd = state.repl_open_cmd
      if horizontal == true then state.repl_open_cmd = require("iron.view").split.botright(0.35) end
      local ok, err = pcall(iron.repl_for, repl_ft())
      state.repl_open_cmd = open_cmd
      if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
      vim.schedule(function()
        if not vim.api.nvim_win_is_valid(win) then return end
        vim.api.nvim_set_current_win(win)
        pcall(vim.api.nvim_win_set_cursor, win, pos)
        if insert then vim.cmd "startinsert" else vim.cmd "stopinsert" end
      end)
    end

    local function set_keymaps(args)
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, "<LocalLeader>" .. lhs, rhs, { buffer = args.buf, desc = desc })
      end
      map("n", "rf", function() start_repl() end, "Start REPL")
      map("n", "rF", function() start_repl(true) end, "Start REPL in a horizontal split")
      map("n", "rq", function() iron.close_repl(repl_ft()) end, "Quit REPL")
      map("n", "rR", "<Cmd>IronRestart<CR>", "Restart REPL")
      map("n", "rw", "<Cmd>IronFocus<CR>", "Focus REPL window")
      map("n", "rr", function() iron.send(repl_ft(), string.char(12)) end, "Clear REPL (Ctrl-L)")
      map("n", "ri", function()
        local meta = require("iron.state").get_repl(repl_ft())
        if meta and meta.job then vim.fn.chansend(meta.job, string.char(3)) end
      end, "Interrupt REPL (Ctrl-C)")
      map("n", "l", function() send_line(false) end, "Send line")
      map("n", "d", function() send_line(true) end, "Send line, move down")
      map("x", "ss", function() iron.visual_send() end, "Send selection")
      map("x", "sd", function()
        iron.visual_send()
        goto_next_nonblank(vim.fn.line "'>" + 1)
      end, "Send selection, move down")
      map("n", "pp", function() send_paragraph(false) end, "Send paragraph")
      map("n", "pd", function() send_paragraph(true) end, "Send paragraph, move down")
      map("n", "fc", function() send_function(false) end, "Send enclosing function/class")
      map("n", "fd", function() send_function(true) end, "Send enclosing function/class, move down")
      map("n", "aa", function() iron.send_file() end, "Send file")
      map("n", "cc", function() iron.send_code_block(false) end, "Send cell (# %%)")
      map("n", "cd", function() iron.send_code_block(true) end, "Send cell, move to next")
      map("n", "m", function() iron.run_motion "send_motion" end, "Send motion")
      local cmds = inspect[repl_ft(args.buf)]
      for key, desc in pairs { h = "help", p = "print", n = "names/attributes", t = "type", s = "summary" } do
        if cmds[key] then map("n", "r" .. key, function() word_cmd(key) end, desc .. " of word under cursor") end
      end
      if cmds.l then map("n", "rl", function() word_cmd "l" end, "List workspace variables") end

      -- RStudio-style Ctrl+Enter (as in R buffers): start the REPL if none is running (,rf),
      -- otherwise send the statement under the cursor (whole block, like R) / selection and move
      -- down. Alt+Enter: paragraph (,pd). ,d still sends exactly one line.
      local function running()
        local meta = require("iron.state").get_repl(repl_ft())
        return meta and meta.job and vim.fn.jobwait({ meta.job }, 0)[1] == -1
      end
      local function or_start(fn, horizontal)
        return function()
          if not running() then return start_repl(horizontal) end
          -- console running but its window was closed: show it again, then send
          require("console_show").ensure(require("iron.state").get_repl(repl_ft()).bufnr, horizontal)
          fn()
        end
      end
      local o = { buffer = args.buf }
      vim.keymap.set(
        { "n", "i" },
        "<C-CR>",
        or_start(function() send_statement(true) end),
        vim.tbl_extend("force", o, { desc = "Start REPL / send statement, move down" })
      )
      vim.keymap.set("x", "<C-CR>", or_start(function()
        iron.visual_send()
        goto_next_nonblank(vim.fn.line "'>" + 1)
      end), vim.tbl_extend("force", o, { desc = "Start REPL / send selection, move down" }))
      -- Ctrl+Shift+Enter: the same, but a new console opens in a horizontal split
      vim.keymap.set(
        { "n", "i" },
        "<C-S-CR>",
        or_start(function() send_statement(true) end, true),
        vim.tbl_extend("force", o, { desc = "Start REPL (horizontal split) / send statement, move down" })
      )
      vim.keymap.set("x", "<C-S-CR>", or_start(function()
        iron.visual_send()
        goto_next_nonblank(vim.fn.line "'>" + 1)
      end, true), vim.tbl_extend("force", o, { desc = "Start REPL (horizontal split) / send selection, move down" }))
      vim.keymap.set(
        { "n", "i" },
        "<M-CR>",
        or_start(function() send_paragraph(true) end),
        vim.tbl_extend("force", o, { desc = "Start REPL / send paragraph, move down" })
      )
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = fts,
      desc = "R.nvim-style REPL keymaps (iron.nvim)",
      callback = set_keymaps,
    })
    -- the plugin is lazy-loaded on FileType, so the buffer(s) that triggered it missed the autocmd
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.tbl_contains(fts, vim.bo[buf].filetype) then set_keymaps { buf = buf } end
    end
  end,
}
