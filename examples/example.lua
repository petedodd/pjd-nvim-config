-- Example Lua script for trying the REPL keys.
-- Ctrl+Enter starts the console, then sends one statement at a time.
-- ,cc sends a cell (blocks between "-- %%" lines), ,fc the function the cursor is in,
-- ,rp / ,rt / ,rn on a word print it / show its type / list its keys.
-- Lua tables are its only data structure: lists and dictionaries are both tables,
-- and lists start at index 1.

-- %% Values
local x = 42
local name = "world"
print("Hello, " .. name .. "! x = " .. x)

-- %% A function
local function fib(n)
  local out = { 0, 1 }
  while #out < n do
    out[#out + 1] = out[#out] + out[#out - 1]
  end
  while #out > n do
    table.remove(out)
  end
  return out
end

print(table.concat(fib(10), " "))

-- %% A loop
for i = 1, 3 do
  print(i, i ^ 2)
end

-- %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn
local heights = { Ann = 1.62, Bob = 1.80, Cat = 1.71 }
local sum, count = 0, 0
for _, h in pairs(heights) do
  sum, count = sum + h, count + 1
end
local avg = sum / count
print(string.format("mean height %.2f", avg))
for k, v in pairs(heights) do
  if v > avg then print(k) end
end
