-- Python / Julia REPL: send code from the buffer to a console, with the same `,` keys as R.nvim
-- https://github.com/Vigemus/iron.nvim
-- Python uses IPython when it is on PATH (e.g. installed in the venv picked with <Leader>lv),
-- otherwise plain python3. "Chunks" are `# %%` cells (Spyder / VS Code / Jupytext convention).

local fts = { "python", "julia" }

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
}

local function python_repl()
  if vim.fn.executable "ipython" == 1 then
    -- --no-autoindent: pasted code is already indented
    return { "ipython", "--no-autoindent", "--no-confirm-exit" }
  end
  return { vim.fn.executable "python3" == 1 and "python3" or "python" }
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
        },
        repl_open_cmd = require("iron.view").split.vertical.botright(0.4),
      },
      keymaps = {}, -- set buffer-locally below so they only exist in python/julia buffers
      highlight = { italic = true },
      ignore_blank_lines = true,
    }

    local function send(lines) iron.send(vim.bo.filetype, lines) end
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

    -- Python: the "function" is the enclosing top-level def/class (treesitter)
    local function send_function(move)
      local node = vim.treesitter.get_node()
      local target
      while node do
        local t = node:type()
        if t:match "function_definition" or t:match "class_definition" or t == "decorated_definition" then
          target = node
        end
        node = node:parent()
      end
      if not target then return vim.notify("Not inside a function", vim.log.levels.WARN) end
      local s, _, e = target:range()
      send(lines(s + 1, e + 1))
      if move then goto_next_nonblank(e + 2) end
    end

    local function word_cmd(key)
      local fmt = inspect[vim.bo.filetype][key]
      send { (fmt:gsub("%%s", vim.fn.expand "<cword>")) }
    end

    local function start_repl()
      vim.cmd "IronRepl"
      vim.cmd.wincmd "p" -- keep the cursor in the script
    end

    local function set_keymaps(args)
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, "<LocalLeader>" .. lhs, rhs, { buffer = args.buf, desc = desc })
      end
      map("n", "rf", start_repl, "Start REPL")
      map("n", "rq", function() iron.close_repl(vim.bo.filetype) end, "Quit REPL")
      map("n", "rR", "<Cmd>IronRestart<CR>", "Restart REPL")
      map("n", "rw", "<Cmd>IronFocus<CR>", "Focus REPL window")
      map("n", "rr", function() iron.send(vim.bo.filetype, string.char(12)) end, "Clear REPL (Ctrl-L)")
      map("n", "ri", function()
        local meta = require("iron.state").get_repl(vim.bo.filetype)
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
      for key, desc in pairs { h = "help", p = "print", n = "names/attributes", t = "type", s = "summary" } do
        map("n", "r" .. key, function() word_cmd(key) end, desc .. " of word under cursor")
      end
      map("n", "rl", function() word_cmd "l" end, "List workspace variables")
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
