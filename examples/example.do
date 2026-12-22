* Example Stata do-file for trying the REPL keys.
* Ctrl+Enter starts the console, then sends one statement at a time.
* ,cc sends a cell (blocks between "* %%" lines); ,rp / ,rn / ,rs on a variable
* list it / describe it / summarize it; ,rl describes the data set.

* %% Values (locals survive between sends)
local x = 42
display "Hello, world! x = `x'"

* %% A loop
forvalues i = 1/3 {
    display `i' " " `i'^2
}

* %% A small data set: put the cursor on `height` and try ,rp ,rn ,rs
clear
input str3 name height
"Ann" 1.62
"Bob" 1.80
"Cat" 1.71
end
summarize height
list name if height > r(mean)

* %% A long command split with ///
generate tall = ///
    height > 1.7
tabulate tall
