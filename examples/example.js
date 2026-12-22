// Example JavaScript (Node) script for trying the REPL keys.
// Ctrl+Enter starts the console, then sends one statement at a time.
// ,cc sends a cell (blocks between "// %%" lines), ,fc the function the cursor is in,
// ,rp / ,rt / ,rn / ,rs on a word print it / typeof / Object.keys / console.table.
// Note: Node has no print(); use console.log().

// %% Values
const x = 42;
const name = "world";
console.log(`Hello, ${name}! x = ${x}`);

// %% A function
function fib(n) {
  const out = [0, 1];
  while (out.length < n) {
    out.push(out.at(-1) + out.at(-2));
  }
  return out.slice(0, n);
}

console.log(fib(10).join(" "));

// %% A loop, and an arrow function
for (let i = 1; i <= 3; i++) {
  console.log(i, i ** 2);
}
const square = (i) => i ** 2;

// %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn ,rs
const heights = { Ann: 1.62, Bob: 1.8, Cat: 1.71 };
const avg =
  Object.values(heights).reduce((a, b) => a + b, 0) / Object.keys(heights).length;
console.log(`mean height ${avg.toFixed(2)}`);
Object.entries(heights)
  .filter(([, v]) => v > avg)
  .map(([k]) => k);
