;;; MAP CONFIG KEY
(map! :leader
  "SPC" nil
  :desc "M-x" "SPC" #'execute-extended-command
  ;; Giống neo-tree: SPC e bật/tắt cây thư mục, SPC E nhảy tới file đang mở
  :desc "File tree (toggle)"     "e" #'+treemacs/toggle
  :desc "File tree (find file)"  "E" #'treemacs-find-file)

;;; TREEMACS (file tree kiểu neo-tree)
(after! treemacs
  (setq treemacs-width 32)
  (treemacs-git-mode 'deferred)          ; hiện trạng thái git
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1))           ; tự refresh khi file thay đổi

;; Phím kiểu neo-tree: a = tạo file, A = tạo folder, r = refresh
(map! :after treemacs-evil
      :map evil-treemacs-state-map
      "a" #'treemacs-create-file
      "A" #'treemacs-create-dir
      "r" #'treemacs-rename
      "R" #'treemacs-refresh)
