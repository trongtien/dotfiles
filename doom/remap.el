(map! :leader
      "w w" #'save-buffer
      "f" #'format
      "q" #'quit-window
      )


(map! :n "s j" #'evil-window-down
      :n "s k" #'evil-window-up
      :n "s h" #'evil-window-left
      :n "s l" #'evil-window-right
      :n "s s" #'split-window-below
      :n "s v" #'split-window-right
)


;;;
;;;
;;; Custom function replace text all and next text
;;; Config replace text in file
(defun my/ex-substitute--quote (str)
  "Escape STR cho regex kiểu vim (Doom bật `evil-ex-search-vim-style-regexp')."
  (replace-regexp-in-string "[][\\\\/.*^$~]" "\\\\\\&" str))

(defun my/ex-substitute (flags)
  (let* ((visual (evil-visual-state-p))
         (word   (unless visual (thing-at-point 'symbol t)))
         (pat    (if word (concat "\\<" (my/ex-substitute--quote word) "\\>") ""))
         (back   (+ (length flags) (if word 1 2))))
    (minibuffer-with-setup-hook
        (:append (lambda () (backward-char back)))
      (evil-ex (concat (if visual "'<,'>" "%") "s/" pat "//" flags)))))

(defun my/replace-all ()     "Replace all' (:s///g)."        (interactive) (my/ex-substitute "g"))

;;; Action active replace
;;; key y accept text replace
;;; key n next text
;;; key a all text and stop
;;; key l replace text current and stop
;;; key q / ENC stop
(defun my/replace-confirm () "Replace confirm(:s///gc)." (interactive) (my/ex-substitute "gc"))

(map! :desc "Replace all"     :nv "r a" #'my/replace-all
      :desc "Replace confirm" :nv "r c" #'my/replace-confirm)
