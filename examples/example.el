;;; example.el --- Example Emacs Lisp file for trying the REPL keys  -*- lexical-binding: t; -*-
;;
;; Ctrl+Enter starts the console (a small REPL in `emacs --batch'), then sends the whole
;; top-level form the cursor is in. ,cc sends a cell (blocks between ";; %%" lines).
;; On a word: ,rh documentation, ,rp value, ,rt type-of, ,rs function definition, ,rn apropos.
;; The console has no buffers or windows to show: it is for trying out functions and values.

;; %% Values
(defvar my-x 42)
(defvar my-name "world")
(message "Hello, %s! x = %d" my-name my-x)

;; %% A function
(defun my-fib (n)
  "Return the first N Fibonacci numbers as a list."
  (let ((out (list 1 0)))
    (while (< (length out) n)
      (push (+ (car out) (cadr out)) out))
    (seq-take (reverse out) n)))

(my-fib 10)

;; %% A loop
(dotimes (i 3)
  (message "%d %d" (1+ i) (* (1+ i) (1+ i))))

;; %% A small data set: put the cursor on my-heights and try ,rp ,rt
(defvar my-heights '(("Ann" . 1.62) ("Bob" . 1.80) ("Cat" . 1.71)))
(defvar my-avg
  (/ (apply #'+ (mapcar #'cdr my-heights)) (length my-heights)))
(message "mean height %.2f" my-avg)
(mapcar #'car (seq-filter (lambda (p) (> (cdr p) my-avg)) my-heights))

;;; example.el ends here
