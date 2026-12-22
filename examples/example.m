% Example MATLAB script for trying the REPL keys (runs in Octave when MATLAB is not installed).
% Ctrl+Enter starts the console, then sends one statement at a time.
% ,cc sends a cell (blocks between "%%" lines); ,rp / ,rt / ,rn on a word
% disp() it / class() it / fieldnames() it; ,rl lists the workspace (whos).

%% Values
x = 42;
name = 'world';
fprintf('Hello, %s! x = %d\n', name, x);

%% A loop
for i = 1:3
  fprintf('%d %d\n', i, i^2);
end

%% Fibonacci numbers, built in a while loop
n = 10;
f = [0 1];
while numel(f) < n
  f(end + 1) = f(end) + f(end - 1);
end
disp(f)

%% A small data set: put the cursor on `heights` and try ,rp ,rt ,rn
heights = struct('Ann', 1.62, 'Bob', 1.80, 'Cat', 1.71);
v = struct2cell(heights);
avg = mean([v{:}]);
fprintf('mean height %.2f\n', avg);
names = fieldnames(heights);
tall = names([v{:}] > avg)
