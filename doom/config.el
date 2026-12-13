(setq doom-theme 'doom-dracula)
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font Mono" :size 13.0))
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

;;; Load config file
;;; Default path doom/
;;;
(load! "tree-file")
(load! "search-file")
(load! "git")
(load! "remap")
(load! "quickfix")

;;; Mở Emacs ở chế độ toàn màn hình (cả frame đầu và frame mới từ emacsclient)
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;;; Focus ngay vào frame mới từ emacsclient, không hiện thông báo "Emacs is ready"
;; GNOME chặn app tự lấy focus (hiện notification thay vì focus). Gửi
;; _NET_ACTIVE_WINDOW với source=2 (như taskbar/pager) thì GNOME cho phép.
(defun my/focus-new-frame (&optional frame)
  (let ((frame (or frame (selected-frame))))
    (when (eq (framep frame) 'x)
      (raise-frame frame)
      (x-send-client-message nil 0 frame "_NET_ACTIVE_WINDOW" 32 '(2 0 0))
      (select-frame-set-input-focus frame))))
(add-hook 'server-after-make-frame-hook #'my/focus-new-frame)

;;; AUTOCOMPLETE (corfu + eglot)
(after! corfu
  (setq corfu-auto t                 ; tự bật popup khi gõ
        corfu-auto-delay 0.1         ; độ trễ trước khi hiện gợi ý
        corfu-auto-prefix 2          ; gõ 2 ký tự thì bắt đầu gợi ý
        corfu-preview-current nil))  ; không chèn sẵn candidate khi di chuyển

(after! eglot
  (setq eglot-events-buffer-size 0)) ; tắt log event cho nhẹ

;;; SQL: Doom không có module sql, tự gắn eglot với sqls
(set-eglot-client! 'sql-mode '("sqls"))
(add-hook 'sql-mode-local-vars-hook #'lsp! 'append)

;;; SQL: Doom không có module sql, tự gắn eglot với sqls
(set-eglot-client! 'sql-mode '("sqls"))
(add-hook 'sql-mode-local-vars-hook #'lsp! 'append)

;;; FIX: SPC c a -> "Edits on `x' require version N, have N+1"
;; `refactor' (eglot code actions) reuses actions cached by the eldoc hint
;; (`refactor-suggestion') when the bounds match, even if the buffer changed
;; since. Those carry a stale document version, so applying them fails.
;; Drop the cached suggestion so code actions are always requested fresh.
(defun my/refactor-drop-stale-suggestion (&rest _)
  (when (and (boundp 'refactor--suggestion-overlay)
             (overlay-buffer refactor--suggestion-overlay))
    (delete-overlay refactor--suggestion-overlay)))
(advice-add 'refactor :before #'my/refactor-drop-stale-suggestion)

;; Message lỗi/cảnh báo hiện ở cuối mọi dòng có lỗi (giống virtual_text bên nvim)
(use-package! flyover
  :hook (flycheck-mode . flyover-mode)
  :init
  (setq flyover-base-height 1.0)              ; chữ cùng cỡ với code
  :config
  (setq flyover-checkers '(flycheck)
        flyover-levels '(error warning info)
        flyover-show-at-eol t
        flyover-show-virtual-line nil
        flyover-show-icon nil                 ; không có ô icon
        flyover-border-style 'none            ; không viền
        flyover-text-tint nil)                ; giữ đúng màu error/warning
  ;; Chỉ hiện chữ, bỏ nền
  (defadvice! my/flyover-no-background-a (colors)
    :filter-return #'flyover--get-face-colors
    (cons (car colors) 'unspecified)))

;; C-n / C-SPC trong insert mode: popup đang mở thì chọn tiếp, chưa mở thì hiện autocompletion
(defun my/corfu-next-or-complete (&optional arg)
  (interactive "p")
  (if corfu--candidates
      (corfu-next arg)
    (completion-at-point)))
(map! :after corfu
      :map corfu-mode-map
      :i "C-n"   #'my/corfu-next-or-complete
      :i "C-SPC" #'completion-at-point)

;; Đóng frame cuối cùng thì tắt luôn daemon (lần sau `emacs` tự khởi động lại)
(defun my/kill-daemon-when-last-frame-closed (_frame)
  (when (and (daemonp)
             (not (cl-some (lambda (f) (frame-parameter f 'client)) (frame-list))))
    (run-at-time 0 nil (lambda ()
                         (save-some-buffers t)
                         (kill-emacs)))))
(add-hook 'after-delete-frame-functions #'my/kill-daemon-when-last-frame-closed)
