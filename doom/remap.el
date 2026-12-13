(map! :leader
      "w w" #'save-buffer
      "f" #'format
      "q" #'kill-this-buffer
)


(map! :n "s j" #'evil-window-down
      :n "s k" #'evil-window-up
      :n "s h" #'evil-window-left
      :n "s l" #'evil-window-right
      :n "s s" #'split-window-below
      :n "s v" #'split-window-right
)


;;; REPLACE: mở sẵn :s trong ex, chỉ cần gõ chuỗi mới rồi Enter
;; Normal: lấy từ dưới con trỏ, phạm vi cả buffer  -> :%s/\<từ\>/|/g(c)
;; Visual: phạm vi là vùng chọn, tự gõ pattern     -> :'<,'>s/|//g(c)
(defun my/ex-substitute--quote (str)
  "Escape STR cho regex kiểu vim (Doom bật `evil-ex-search-vim-style-regexp')."
  (replace-regexp-in-string "[][\\\\/.*^$~]" "\\\\\\&" str))

(defun my/ex-substitute (flags)
  "Mở ex prompt `:s' với FLAGS, đặt sẵn con trỏ vào chỗ cần gõ."
  (let* ((visual (evil-visual-state-p))
         (word   (unless visual (thing-at-point 'symbol t)))
         (pat    (if word (concat "\\<" (my/ex-substitute--quote word) "\\>") ""))
         (back   (+ (length flags) (if word 1 2))))
    (minibuffer-with-setup-hook
        (:append (lambda () (backward-char back)))
      (evil-ex (concat (if visual "'<,'>" "%") "s/" pat "//" flags)))))

(defun my/replace-all ()     "Thay tất cả (:s///g)."        (interactive) (my/ex-substitute "g"))
(defun my/replace-confirm () "Thay, hỏi từng chỗ (:s///gc)." (interactive) (my/ex-substitute "gc"))

(map! :desc "Replace all"     :nv "r a" #'my/replace-all
      :desc "Replace confirm" :nv "r c" #'my/replace-confirm)
