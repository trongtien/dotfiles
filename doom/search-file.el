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

;; Giống <C-q> của snacks/telescope: đẩy toàn bộ kết quả đang tìm ra một
;; buffer danh sách (kiểu quickfix). Duyệt bằng ]q / [q (xem bên dưới).
(map! :after vertico
      :map vertico-map
      "C-q" #'embark-export)

;;; QUICKFIX: buffer kết quả (grep / compilation / embark export)
;; - RET: mở file; nếu file đã hiển thị ở 1 window (kể cả frame khác) thì
;;   focus sang window đó; sau đó đóng window danh sách (buffer vẫn giữ).
;; - ]q / [q: đi tới kết quả kế / trước trong danh sách, không bật lại danh sách.
;; - sq: mở lại danh sách.
(defvar my/qf-buffer nil "Buffer quickfix gần nhất.")

(defun my/qf--remember ()

  (setq my/qf-buffer (current-buffer)))
(add-hook 'compilation-mode-hook #'my/qf--remember) ; grep-mode cũng chạy hook này

(defun my/qf-visit ()
  "Mở kết quả tại con trỏ, ưu tiên window đang hiển thị file, rồi đóng danh sách."
  (interactive)
  (let ((qf-win (selected-window))
        (display-buffer-overriding-action
         '((display-buffer-reuse-window
            display-buffer-use-some-window
            display-buffer-pop-up-window)
           (reusable-frames . visible))))
    (setq my/qf-buffer (current-buffer))
    (compile-goto-error)
    (when (and (window-live-p qf-win)
               (not (eq qf-win (selected-window)))
               (> (length (window-list (window-frame qf-win) 'nomini)) 1))
      (delete-window qf-win))))

(defun my/qf--go (n)
  (unless (buffer-live-p my/qf-buffer)
    (user-error "Chưa có danh sách quickfix"))
  (let ((next-error-find-buffer-function (lambda (&rest _) my/qf-buffer))
        ;; danh sách đang đóng thì không tự bật lại
        (display-buffer-overriding-action
         (if (get-buffer-window my/qf-buffer 'visible)
             display-buffer-overriding-action
           '(display-buffer-no-window (allow-no-window . t)))))
    (next-error n)))

(defun my/qf-next (n) "Kết quả kế tiếp." (interactive "p") (my/qf--go n))
(defun my/qf-prev (n) "Kết quả trước." (interactive "p") (my/qf--go (- n)))

(defun my/qf-open ()
  "Mở lại danh sách quickfix."
  (interactive)
  (unless (buffer-live-p my/qf-buffer)
    (user-error "Chưa có danh sách quickfix"))
  (pop-to-buffer my/qf-buffer))

(map! :n "]q" #'my/qf-next
      :n "[q" #'my/qf-prev
      :desc "Quickfix list" :n "sq" #'my/qf-open)

(map! :after compile
      :map compilation-mode-map
      :n "RET" #'my/qf-visit
      "RET"    #'my/qf-visit)
(map! :after grep
      :map grep-mode-map
      :n "RET" #'my/qf-visit
      "RET"    #'my/qf-visit)
