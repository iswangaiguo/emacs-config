;;; init.el --- Minimal Emacs configuration with Evil mode -*- lexical-binding: t; -*-

;; 启动页与界面设置：关闭欢迎页、空白 *scratch*，隐藏顶部工具栏图标
(setq inhibit-startup-screen t)
(setq initial-scratch-message nil)
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))

;; 让 macOS 默认中文字体与 Menlo 保持 2:1 宽度，解决 Org Agenda 标签等中英混排不齐
(when (display-graphic-p)
  (dolist (font '("PingFang SC" "Hiragino Sans GB" "STHeiti"))
    (add-to-list 'face-font-rescale-alist (cons font 1.2))))

;; 记录最近打开的文件（M-x recentf-open 快速重开）
(recentf-mode 1)

;; 原生竖排模糊补全（C-x b / C-x C-f / M-x 等）
(fido-vertical-mode 1)

;; 包管理：在官方默认源（gnu / nongnu）基础上添加 MELPA
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; 使用 Emacs 内置的 use-package
(require 'use-package)

;; Evil（Vim 编辑模式）
(use-package evil
  :ensure t
  :init
  ;; 使用 Emacs 内置 undo-redo，使 Vim 的 u / C-r 撤销与重做正常工作
  (setq evil-undo-system 'undo-redo)
  ;; 交由 evil-collection 统一管理内置界面的键位绑定
  (setq evil-want-keybinding nil)
  :config
  (evil-mode 1))

;; 为 Customize、Dired、Help、Package 等 Emacs 内置界面适配 Vim 键位
(use-package evil-collection
  :after evil
  :ensure t
  :config
  (evil-collection-init))

;; Org-mode：设置默认 org 目录、Agenda 目录与默认收集箱文件
(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :custom
  (org-directory (expand-file-name "~/gdrive/org"))
  (org-agenda-files (list org-directory))
  (org-default-notes-file (expand-file-name "todo.org" org-directory))
  (org-capture-templates
   '(("w" "工作" entry (file+headline "todo.org" "工作")
      "** TODO %?\n   %U\n")
     ("l" "生活与个人" entry (file+headline "todo.org" "生活与个人")
      "** TODO %?\n   %U\n"))))

;; 解决中英文混排下 Org 表格像素对齐问题（GNU ELPA 官方包，不改动默认字体）
(use-package valign
  :ensure t
  :hook (org-mode . valign-mode))

;; 让 GUI Emacs 能找到 Homebrew 和 asdf 下的命令行工具 / 语言服务器
(dolist (dir (list "/opt/homebrew/bin" (expand-file-name "~/.asdf/shims")))
  (when (file-directory-p dir)
    (add-to-list 'exec-path dir)
    (unless (string-match-p (regexp-quote dir) (or (getenv "PATH") ""))
      (setenv "PATH" (concat dir ":" (getenv "PATH"))))))

;; TRAMP 远程路径：继承远程服务器自身的 PATH（自动识别远程 mise / Mason 下的 elixir-ls 等）
(with-eval-after-load 'tramp
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;; Eglot：Emacs 内置 LSP 客户端（本地和远程 TRAMP 打开 Elixir/HEEx 均自动启动）
(use-package eglot
  :ensure nil
  :hook ((elixir-ts-mode . eglot-ensure)
         (heex-ts-mode . eglot-ensure))
  :custom
  (eglot-autoshutdown t)
  :config
  (add-to-list 'eglot-server-programs
               '((elixir-ts-mode heex-ts-mode elixir-mode) . ("elixir-ls"))))

;;; init.el ends here
(put 'dired-find-alternate-file 'disabled nil)
