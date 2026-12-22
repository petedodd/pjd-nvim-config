# Example Ruby script for trying the REPL keys.
# Ctrl+Enter starts the console, then sends one statement at a time.
# ,cc sends a cell (blocks between "# %%" lines), ,fc the method the cursor is in,
# ,rp / ,rt / ,rn on a word pretty-print it / show its class / list its methods.

# %% Values
x = 42
name = "world"
puts "Hello, #{name}! x = #{x}"

# %% A method
def fib(n)
  out = [0, 1]
  out << out[-1] + out[-2] while out.size < n
  out.first(n)
end

puts fib(10).join(" ")

# %% A loop, and the same thing with a block
(1..3).each do |i|
  puts "#{i} #{i**2}"
end
squares = (1..3).map { |i| i**2 }

# %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn
heights = { "Ann" => 1.62, "Bob" => 1.80, "Cat" => 1.71 }
avg = heights.values.sum / heights.size
puts format("mean height %.2f", avg)
heights.select { |_, v| v > avg }.keys
