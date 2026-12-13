;;; search-file.el -*- lexical-binding: t; -*-
;;; Phím search giống nvim (snacks picker): sf, sr, sb, se, sn, sh

;; Doom mặc định dùng `s' cho evil-snipe -> tắt đi để `s' làm prefix
(remove-hook 'doom-first-input-hook #'evil-snipe-mode)

(map! :n "s" nil
      :desc "Find files"         :n "sf" #'projectile-find-file       ; tìm file trong project (có file ẩn)
      :desc "Live grep"          :n "sr" #'+default/search-project    ; ripgrep toàn project
      :desc "Grep word at point" :n "sw" #'+default/search-project-for-symbol-at-point
      :desc "List buffers"       :n "sb" #'consult-buffer
      :desc "Diagnostics"        :n "se" #'consult-flycheck
      :desc "Notifications"      :n "sn" #'view-echo-area-messages     ; mở *Messages*
      :desc "Git diff (hunks)"   :n "sh" #'magit-diff-unstaged)

