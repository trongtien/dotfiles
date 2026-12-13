;; Equal <C-q> for snacks/telescope: move all result search
;; buffer list quickfix (kiểu quickfix). Using ]q / [q.
(map! :after vertico
      :map vertico-map
      "C-q" #'embark-export)

;;; QUICKFIX: buffer list result (grep / compilation / embark export)
;; - sq: open quicklix old.
(defvar my/qf-buffer nil "Buffer quickfix old.")

(defun my/qf--remember ()

  (setq my/qf-buffer (current-buffer)))
(add-hook 'compilation-mode-hook #'my/qf--remember) ;

(defun my/qf-visit ()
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
  "open quicklist old"
  (interactive)
  (unless (buffer-live-p my/qf-buffer)
    (user-error "Can not list quickfix"))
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
