;;;; Example Common Lisp file for trying the REPL keys (runs SBCL).
;;;; Ctrl+Enter starts the console, then sends the whole top-level form the cursor is in
;;;; (anywhere inside a defun sends the defun). ,cc sends a cell (blocks between ";; %%" lines).
;;;; On a word: ,rh docstring, ,rp print, ,rt type-of, ,rs describe, ,rn apropos.
;;;; Errors are printed and you stay at the prompt (SBCL's debugger is switched off).

;; %% Values
(defparameter *x* 42)
(defparameter *name* "world")
(format t "Hello, ~a! x = ~a~%" *name* *x*)

;; %% A function
(defun fib (n)
  "Return the first N Fibonacci numbers as a list."
  (let ((out (list 1 0)))
    (loop while (< (length out) n)
          do (push (+ (first out) (second out)) out))
    (subseq (reverse out) 0 n)))

(fib 10)

;; %% A loop
(loop for i from 1 to 3
      do (format t "~a ~a~%" i (* i i)))

;; %% A small data set: put the cursor on *heights* and try ,rp ,rt ,rs
(defparameter *heights* '(("Ann" . 1.62) ("Bob" . 1.80) ("Cat" . 1.71)))
(defparameter *avg*
  (/ (reduce #'+ (mapcar #'cdr *heights*)) (length *heights*)))
(format t "mean height ~,2f~%" *avg*)
(mapcar #'car (remove-if-not (lambda (p) (> (cdr p) *avg*)) *heights*))
