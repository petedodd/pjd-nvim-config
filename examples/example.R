# Example R script for trying the REPL keys (R.nvim).
# Ctrl+Enter starts the console, then sends one statement at a time.
# ,fc sends the function the cursor is in; ,rp / ,rt / ,rn / ,rs on a word
# print it / str() it / names() it / summary() it.

# Values
x <- 42
name <- "world"
cat("Hello, ", name, "! x = ", x, "\n", sep = "")

# A function
fib <- function(n) {
  out <- c(0, 1)
  while (length(out) < n) {
    out <- c(out, sum(tail(out, 2)))
  }
  out[seq_len(n)]
}

print(fib(10))

# A loop
for (i in 1:3) {
  cat(i, i^2, "\n")
}

# A small data set: put the cursor on `heights` and try ,rp ,rt ,rn ,rs
heights <- data.frame(
  name = c("Ann", "Bob", "Cat"),
  height = c(1.62, 1.80, 1.71)
)
avg <- mean(heights$height)
cat(sprintf("mean height %.2f\n", avg))
heights[heights$height > avg, "name"]
