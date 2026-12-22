-- Minimal Lua REPL run with `nvim -l`, used by the iron.nvim Lua console (lua/plugins/repl.lua)
-- when no standalone lua/luajit is installed. It runs on Neovim's LuaJIT, so `vim.inspect` etc.
-- are available. Expressions are printed (tables via vim.inspect); incomplete input (an open
-- `function`, `for`, `{`...) continues on a `>>` prompt, like the standard lua REPL. As there,
-- `local` variables last only for one chunk: use globals for things to keep.
local unpack = table.unpack or unpack
local pending = {}

local function show(...)
  local n = select("#", ...)
  if n == 0 then return end
  local out = {}
  for i = 1, n do
    local v = select(i, ...)
    out[i] = type(v) == "table" and vim.inspect(v) or tostring(v)
  end
  print(table.concat(out, "\t"))
end

io.stdout:setvbuf "no"
while true do
  io.write(#pending == 0 and "> " or ">> ")
  local line = io.read "l"
  if not line then break end
  table.insert(pending, line)
  local src = table.concat(pending, "\n")
  -- an expression is printed; `=x` is the Lua 5.1 shorthand for `return x`
  local fn, err1 = load("return " .. src:gsub("^%s*=", ""), "=stdin")
  local err
  if not fn then
    fn, err = load(src, "=stdin")
  end
  local function at_eof(e) return e and e:match "near '?<eof>'?$" end
  if not fn and (at_eof(err) or at_eof(err1)) then
    -- incomplete chunk: wait for more lines
  else
    pending = {}
    if not fn then
      print(err)
    else
      local res = { xpcall(fn, debug.traceback) }
      if res[1] then
        show(unpack(res, 2, table.maxn(res)))
      else
        -- drop this script's own frames from the traceback
        print((tostring(res[2]):gsub("\n%s*%[C%]: in function 'xpcall'.*", "")))
      end
    end
  end
end
