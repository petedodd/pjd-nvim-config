(* Example Mathematica / Wolfram Language script for trying the REPL keys. *)
(* Ctrl+Enter starts the console, then sends one expression at a time (all its lines). *)
(* ,cc sends a cell (blocks between "(* %% *)" lines); ,rh / ,rp / ,rt / ,rn / ,rs on a word *)
(* show ?x / Print / Head / Keys / Dimensions; ,rl lists your symbols. *)
(* The language server underlines problems as you type; K shows the docs for a symbol. *)

(* %% Values *)
x = 42;
name = "world";
Print["Hello, ", name, "! x = ", x]

(* %% A function *)
fib[n_Integer] := Module[{out = {0, 1}},
  While[Length[out] < n,
    AppendTo[out, out[[-1]] + out[[-2]]]
  ];
  Take[out, n]
]

fib[10]

(* %% A loop *)
Do[
  Print[i, " ", i^2],
  {i, 1, 3}
]

(* %% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn *)
heights = <|"Ann" -> 1.62, "Bob" -> 1.80, "Cat" -> 1.71|>;
avg = Mean[Values[heights]];
Print["mean height ", Round[avg, 0.01]]
Keys[Select[heights, # > avg &]]

(* %% A plot (opens no window in the text console; Export writes a file) *)
Export[FileNameJoin[{$TemporaryDirectory, "heights.png"}], BarChart[heights, ChartLabels -> Automatic]]
