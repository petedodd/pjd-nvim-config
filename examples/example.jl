# Example Julia script for trying the REPL keys.
# Ctrl+Enter starts the console, then sends one statement at a time.
# ,cc sends a cell (blocks between "# %%" lines), ,fc the function the cursor is in,
# ,rp / ,rt / ,rn / ,rs on a word display it / typeof / propertynames / summary.

# %% Values
x = 42
name = "world"
println("Hello, $(name)! x = $x")

# %% A function
"""Return the first n Fibonacci numbers."""
function fib(n)
    out = [0, 1]
    while length(out) < n
        push!(out, out[end] + out[end-1])
    end
    return out[1:n]
end

println(fib(10))

# %% A loop
for i in 1:3
    println(i, " ", i^2)
end

# %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn
heights = Dict("Ann" => 1.62, "Bob" => 1.80, "Cat" => 1.71)
avg = sum(values(heights)) / length(heights)
println("mean height ", round(avg; digits = 2))
tall = [k for (k, v) in heights if v > avg]
