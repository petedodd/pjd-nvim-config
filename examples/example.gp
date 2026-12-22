# Example gnuplot script for trying the REPL keys. Plots open in their own window.
# Ctrl+Enter starts the console, then sends one statement at a time.
# ,cc sends a cell (blocks between "# %%" lines); ,rp on a variable prints it,
# ,rl shows all variables.

# %% Values and a function
a = 2.0
f(x) = a * sin(x)
print "f(1) = ", f(1)

# %% A plot
set title "a * sin(x)"
set xrange [0:2*pi]
plot f(x) title "f", cos(x) title "cos"

# %% A small data set, written inline
$heights << EOD
Ann 1.62
Bob 1.80
Cat 1.71
EOD
set title "Heights"
set style fill solid 0.5
set yrange [0:2]
set xrange [*:*]
plot $heights using 0:2:xticlabels(1) with boxes notitle
