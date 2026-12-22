;;; elisp_repl.el --- Minimal Emacs Lisp REPL for a terminal  -*- lexical-binding: t; -*-
;;
;; Used by the iron.nvim Emacs Lisp console (lua/plugins/repl.lua):
;;   emacs -Q --batch -l elisp_repl.el
;; Reads lines from stdin until they hold complete forms, evaluates each form (lexical binding)
;; and prints its value, like M-: or IELM. An unfinished form waits for more lines.
;; Errors are printed and the loop carries on. Output from `message' goes to the same terminal.

(defvar elisp-repl--pending ""
  "Text read so far that does not yet make a complete form.")

(defun elisp-repl--blank-p (s)
  "Non-nil if S has nothing but whitespace and ; comments."
  (string-match-p "\\`\\(?:[ \t\n\r]\\|;[^\n]*\\)*\\'" s))

(defun elisp-repl--eval-pending ()
  "Evaluate every complete form in the pending text; keep an unfinished tail."
  (let ((pos 0) (done nil))
    (while (not done)
      (let ((rest (substring elisp-repl--pending pos)))
        (if (elisp-repl--blank-p rest)
            (setq elisp-repl--pending "" done t)
          (condition-case nil
              (let* ((res (read-from-string elisp-repl--pending pos))
                     (form (car res)))
                (setq pos (cdr res))
                (condition-case err
                    (let ((val (eval form t)))
                      (princ (prin1-to-string val))
                      (terpri))
                  (error (princ (format "Error: %s\n" (error-message-string err))))))
            ;; incomplete form: wait for more lines
            (end-of-file
             (setq elisp-repl--pending rest done t))
            (invalid-read-syntax
             (princ "Error: invalid read syntax\n")
             (setq elisp-repl--pending "" done t))))))))

(defun elisp-repl ()
  "Read-eval-print loop on stdin/stdout."
  (princ (format "Emacs Lisp REPL (Emacs %s). Ctrl-D quits.\n" emacs-version))
  (catch 'eof
    (while t
      ;; no continuation prompt: sent forms arrive as several lines at once, and a "..." per line
      ;; would pile up after the echoed text
      (when (string-empty-p elisp-repl--pending) (princ "ELISP> "))
      (let ((line (condition-case nil (read-from-minibuffer "") (error (throw 'eof nil)))))
        (setq elisp-repl--pending (concat elisp-repl--pending line "\n"))
        (elisp-repl--eval-pending))))
  (terpri))

(elisp-repl)
(kill-emacs 0)
