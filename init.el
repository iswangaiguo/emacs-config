;;; init.el --- Cross-platform Emacs configuration (Windows & macOS) -*- lexical-binding: t; coding: utf-8; -*-

;;; ============================================================
;;; 1. Basic Settings & UI
;;; ============================================================
(setq inhibit-startup-screen t)
(setq initial-scratch-message nil)
(setq make-backup-files nil)
(setq warning-minimum-level :error)

(prefer-coding-system 'utf-8)

(global-display-line-numbers-mode 1)
(electric-pair-mode 1)
(column-number-mode 1)
(recentf-mode 1)
(fido-vertical-mode 1)
(when (fboundp 'which-key-mode)
  (setq which-key-idle-delay 0.5)
  (which-key-mode 1))
(put 'dired-find-alternate-file 'disabled nil)

;; Keep custom-set-variables out of init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

;;; ============================================================
;;; 2. Platform-Specific Fonts & Environment
;;; ============================================================
;; Windows 字体配置
(when (and (eq system-type 'windows-nt) (display-graphic-p))
  (set-face-attribute 'default nil :family "Sarasa Term SC Nerd" :height 102)
  (dolist (charset '(kana han cjk-misc bopomofo))
    (set-fontset-font t charset (font-spec :family "Sarasa Term SC Nerd"))))

;; macOS 字体缩放与 Homebrew / asdf PATH 配置
(when (eq system-type 'darwin)
  ;; 让 macOS 默认中文字体与 Menlo 保持 2:1 宽度，解决 Org Agenda 标签等中英混排不齐
  (when (display-graphic-p)
    (dolist (font '("PingFang SC" "Hiragino Sans GB" "STHeiti"))
      (add-to-list 'face-font-rescale-alist (cons font 1.2))))

  ;; 让 GUI Emacs 能找到 Homebrew 和 asdf 下的命令行工具 / 语言服务器
  (dolist (dir (list "/opt/homebrew/bin" (expand-file-name "~/.asdf/shims")))
    (when (file-directory-p dir)
      (add-to-list 'exec-path dir)
      (unless (string-match-p (regexp-quote dir) (or (getenv "PATH") ""))
        (setenv "PATH" (concat dir ":" (getenv "PATH")))))))

;;; ============================================================
;;; 3. Package Management (ELPA / MELPA + use-package)
;;; ============================================================
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(require 'use-package)
(setq use-package-always-ensure t)

;;; ============================================================
;;; 4. Vim Editing Mode (Evil + Evil Collection)
;;; ============================================================
(use-package evil
  :init
  (setq evil-want-keybinding nil)
  (setq evil-undo-system 'undo-redo)
  :config
  (evil-mode 1))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;; 空格键（SPC）语义菜单（Normal / Visual 模式下配合 which-key 使用）
(with-eval-after-load 'evil
  (defvar-keymap my/file-map
    "f" #'find-file
    "r" #'recentf-open
    "s" #'save-buffer
    "d" #'dired)

  (defvar-keymap my/buffer-map
    "b" #'switch-to-buffer
    "d" #'kill-current-buffer)

  (defvar-keymap my/window-map
    "v" #'split-window-right
    "s" #'split-window-below
    "d" #'delete-window
    "o" #'delete-other-windows
    "h" #'evil-window-left
    "j" #'evil-window-down
    "k" #'evil-window-up
    "l" #'evil-window-right)

  (defvar-keymap my/org-map
    "a" #'org-agenda
    "c" #'org-capture
    "t" #'org-todo
    "n" #'org-add-note
    "s" #'org-schedule
    "d" #'org-deadline
    "q" #'org-set-tags-command
    "$" #'org-archive-subtree)

  (defvar-keymap my/leader-map
    "f" (cons "+file" my/file-map)
    "b" (cons "+buffer" my/buffer-map)
    "w" (cons "+window" my/window-map)
    "o" (cons "+org" my/org-map))

  (evil-define-key '(normal visual) 'global (kbd "SPC") my/leader-map))

;;; ============================================================
;;; 5. Completion, LSP (Eglot) & TRAMP
;;; ============================================================
(use-package company
  :init (global-company-mode)
  :config
  (setq company-minimum-prefix-length 1)
  (setq company-tooltip-align-annotations t)
  (setq company-idle-delay 0.0)
  (setq company-selection-wrap-around t)
  (setq company-transformers '(company-sort-by-occurrence)))

;; TRAMP 远程路径：继承远程服务器自身的 PATH（自动识别远程 mise / Mason 下的 elixir-ls 等）
(with-eval-after-load 'tramp
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;; Eglot：Emacs 内置 LSP 客户端（Python + 本地/远程 Elixir/HEEx）
(use-package eglot
  :ensure nil
  :hook ((python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (elixir-ts-mode . eglot-ensure)
         (heex-ts-mode . eglot-ensure))
  :custom
  (eglot-autoshutdown t)
  :config
  (add-to-list 'eglot-server-programs
               '((elixir-ts-mode heex-ts-mode elixir-mode) . ("elixir-ls"))))

;;; ============================================================
;;; 6. Org-mode & Valign
;;; ============================================================
(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :custom
  (org-directory (if (eq system-type 'windows-nt)
                     "G:/我的云端硬盘/org"
                   (expand-file-name "~/gdrive/org")))
  (org-agenda-files (list org-directory))
  (org-default-notes-file (expand-file-name "todo.org" org-directory))
  (org-capture-templates
   '(("w" "工作" entry (file+headline "todo.org" "工作")
      "** TODO %?\n   %U\n")
     ("l" "生活与个人" entry (file+headline "todo.org" "生活与个人")
      "** TODO %?\n   %U\n"))))

;; 解决中英文混排下 Org 表格像素对齐问题
(use-package valign
  :hook (org-mode . valign-mode))

;;; ============================================================
;;; 7. EAF (Emacs Application Framework, Windows only)
;;; ============================================================
(let ((eaf-dir (expand-file-name "site-lisp/emacs-application-framework"
                                 user-emacs-directory)))
  (when (and (eq system-type 'windows-nt) (file-directory-p eaf-dir))
    (require 'cl-lib)
    (add-to-list 'load-path eaf-dir)
    (setq eaf-python-command "C:/Python314/python.exe")

    (require 'eaf)
    (require 'eaf-browser)
    (require 'eaf-pdf-viewer)
    (require 'eaf-image-viewer)
    (require 'eaf-markdown-previewer)

    ;; EAF + Evil compatibility
    (evil-set-initial-state 'eaf-mode 'emacs)
    (add-to-list 'evil-insert-state-modes 'eaf-edit-mode)
    (eaf-bind-key clear_focus "<escape>" eaf-browser-keybinding)

    ;; Open EAF browser in a right-hand sidebar (40% width) automatically
    (defun my/eaf-select-or-create-sidebar (&rest _args)
      "Select an existing EAF window or create a right-hand sidebar (40% width)."
      (unless (derived-mode-p 'eaf-mode)
        (let ((eaf-win (cl-find-if
                        (lambda (w)
                          (with-current-buffer (window-buffer w)
                            (derived-mode-p 'eaf-mode)))
                        (window-list))))
          (if eaf-win
              (select-window eaf-win)
            (let ((sidebar (split-window-right (round (* 0.6 (window-total-width))))))
              (select-window sidebar))))))

    (defun my/eaf-close-sidebar ()
      "Close any visible EAF sidebar window."
      (interactive)
      (dolist (w (window-list))
        (when (with-current-buffer (window-buffer w)
                (derived-mode-p 'eaf-mode))
          (when (> (length (window-list)) 1)
            (delete-window w)))))

    (advice-add 'eaf-open-browser :before #'my/eaf-select-or-create-sidebar)
    (global-set-key (kbd "C-c b") #'eaf-open-browser)
    (global-set-key (kbd "C-c B") #'my/eaf-close-sidebar)))

;;; init.el ends here
