;;; git.el -*- lexical-binding: t; -*-
;;
;; Bổ sung tính năng git cho Doom (magit + vc-gutter + smerge).
;; Doom đã có sẵn dưới SPC g: g (status), b (checkout), B (blame), L (log file),
;; s/r (stage/revert hunk), S/U (stage/unstage file), t (time machine),
;; y (copy link remote), o o (mở file trên GitHub), c c (commit)...
;; File này thêm phần còn thiếu cho công việc hằng ngày.

;; ─── Magit ───────────────────────────────────────────────────────
(after! magit
  (setq magit-diff-refine-hunk 'all            ; highlight từng chữ thay đổi ở mọi hunk
        magit-save-repository-buffers 'dontask ; tự lưu buffer trước khi chạy lệnh git
        magit-revision-show-gravatars nil
        magit-diff-paint-whitespace-lines 'all)
  ;; Hiện thêm section stash/recent commit trong magit-status
  (setq magit-log-section-commit-count 15))

;; ─── Commit message ──────────────────────────────────────────────
(after! git-commit
  (setq git-commit-summary-max-length 72      ; dòng tiêu đề tối đa 72 ký tự
        git-commit-style-convention-checks '(non-empty-second-line overlong-summary-line)))

;; Đóng khung commit message giống hệt Vim:
;;   :wq / :x / ZZ        → commit (giống C-c C-c)
;;   :w rồi :q            → commit (đã lưu thì :q là xong)
;;   :q khi chưa lưu      → báo lỗi, không làm mất message
;;   :q! / ZQ             → huỷ commit (giống C-c C-k)
(evil-define-command my/with-editor-quit (&optional force)
  "`:q' trong khung commit: đã lưu thì commit, chưa lưu thì báo, `:q!' thì huỷ."
  :repeat nil
  (interactive "<!>")
  (cond (force (with-editor-cancel nil))
        ((buffer-modified-p)
         (user-error "Message chưa lưu: dùng :wq để commit, :q! để huỷ"))
        (t (with-editor-finish nil))))
;; with-editor mặc định gán :q = huỷ commit; :wq / :x / ZZ vốn đã là commit.
(map! :after with-editor
      :map with-editor-mode-map
      [remap evil-quit] #'my/with-editor-quit)

;; ─── Gutter (diff-hl) ────────────────────────────────────────────
(after! diff-hl
  (setq diff-hl-show-staged-changes nil))     ; gutter chỉ hiện thay đổi chưa stage

;; ─── Blame dòng hiện tại (giống gitsigns blame_line) ─────────────
(defun my/git-blame-line ()
  "Hiện commit gần nhất sửa dòng hiện tại."
  (interactive)
  (let ((file (buffer-file-name))
        (line (line-number-at-pos)))
    (unless file (user-error "Buffer không gắn với file"))
    (let* ((default-directory (file-name-directory file))
           (out (with-temp-buffer
                  (unless (zerop (call-process "git" nil t nil "blame" "--porcelain"
                                               "-L" (format "%d,%d" line line)
                                               "--" (file-name-nondirectory file)))
                    (user-error "git blame lỗi: %s" (string-trim (buffer-string))))
                  (buffer-string)))
           (get (lambda (key)
                  (when (string-match (format "^%s \\(.*\\)$" key) out)
                    (match-string 1 out))))
           (hash (substring out 0 8)))
      (if (string-prefix-p "00000000" hash)
          (message "Dòng %d: chưa commit" line)
        (message "%s  %s, %s  •  %s"
                 (propertize hash 'face 'magit-hash)
                 (funcall get "author")
                 (format-time-string "%Y-%m-%d"
                                     (string-to-number (funcall get "author-time")))
                 (funcall get "summary"))))))

;; ─── Xử lý conflict (smerge) ─────────────────────────────────────
(map! :after smerge-mode
      :map smerge-mode-map
      :n "]n" #'smerge-next
      :n "[n" #'smerge-prev)

;; ─── Keymap: SPC g ... ───────────────────────────────────────────
(map! :leader
      (:prefix-map ("g" . "git")
       :desc "Blame dòng hiện tại"     "k"   #'my/git-blame-line
       :desc "Preview hunk"            "h"   #'diff-hl-show-hunk
       :desc "Log tất cả branch"       "a"   #'magit-log-all
       :desc "Rebase interactive"      "i"   #'magit-rebase-interactive
       :desc "Push"                    "p"   #'magit-push-current-to-pushremote
       :desc "Pull"                    "P"   #'magit-pull-from-upstream
       :desc "Worktree"                "w"   #'magit-worktree
       :desc "Cherry-pick"             "x"   #'magit-cherry-pick
       :desc "Reset"                   "X"   #'magit-reset
       (:prefix ("d" . "diff")
        :desc "Diff chưa stage"        "d"   #'magit-diff-unstaged
        :desc "Diff đã stage"          "s"   #'magit-diff-staged
        :desc "Diff file hiện tại"     "f"   #'magit-diff-buffer-file
        :desc "Diff với branch/commit" "r"   #'magit-diff-range
        :desc "Ediff file (3 cửa sổ)"  "e"   #'magit-ediff-dwim)
       (:prefix ("z" . "stash")
        :desc "Stash tất cả"           "z"   #'magit-stash-both
        :desc "Stash (menu)"           "s"   #'magit-stash
        :desc "Danh sách stash"        "l"   #'magit-stash-list
        :desc "Pop stash"              "p"   #'magit-stash-pop
        :desc "Apply stash"            "a"   #'magit-stash-apply)
       (:prefix ("m" . "merge conflict")
        :desc "Conflict kế tiếp"       "n"   #'smerge-next
        :desc "Conflict trước"         "N"   #'smerge-prev
        :desc "Giữ của mình (upper)"   "u"   #'smerge-keep-upper
        :desc "Giữ của họ (lower)"     "l"   #'smerge-keep-lower
        :desc "Giữ cả hai"             "a"   #'smerge-keep-all
        :desc "Giữ bản tại con trỏ"    "c"   #'smerge-keep-current
        :desc "Ediff 3-way"            "e"   #'smerge-ediff
        :desc "Merge (menu)"           "m"   #'magit-merge)
       (:prefix ("l" . "list")
        :desc "Branches & tags"        "b"   #'magit-show-refs
        :desc "Log file hiện tại"      "f"   #'magit-log-buffer-file
        :desc "Log hàm tại con trỏ"    "t"   #'magit-log-trace-definition)))
