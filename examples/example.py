# Example Python script for trying the REPL keys.
# Ctrl+Enter starts the console, then sends one statement at a time.
# ,cc sends a cell (blocks between "# %%" lines), ,fc the function the cursor is in,
# ,rp / ,rt / ,rn on a word print it / show its type / list its attributes.

# %% Values
x = 42
name = "world"
print(f"Hello, {name}! x = {x}")

# %% A function
def fib(n):
    """Return the first n Fibonacci numbers."""
    out = [0, 1]
    while len(out) < n:
        out.append(out[-1] + out[-2])
    return out[:n]


print(fib(10))

# %% A loop
for i in range(1, 4):
    print(i, i**2)

# %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn
heights = {"Ann": 1.62, "Bob": 1.80, "Cat": 1.71}
mean = sum(heights.values()) / len(heights)
print(f"mean height {mean:.2f}")
tall = [k for k, v in heights.items() if v > mean]
tall
