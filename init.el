;;; init.el --- 跨平台 Emacs 主配置文件 (Windows & macOS) -*- lexical-binding: t; coding: utf-8; -*-
;;
;; ============================================================================
;; 【Emacs 新手快速导读】
;; - 本文件是 Emacs 的主配置文件，每次启动 Emacs 时都会自动从上到下执行。
;; - 常见语法小抄：
;;     (setq 变量名 值)   —— 设置一个变量的值
;;     t / nil            —— 分别代表“真(开启)”与“假(关闭/空)”
;;     1 / -1             —— 开启 / 关闭某个 minor-mode（功能模式）时常用
;;     (when 条件 代码)   —— 满足条件时才执行后面的代码
;;     (require '插件名)  —— 加载某个内置或已安装的模块
;; - 常见快捷键写法：
;;     C-x  表示按住 Ctrl 再按 x
;;     M-x  表示按住 Alt (macOS 为 Option) 再按 x，用来按名称运行任意命令
;;     C-c a 表示先按 Ctrl+c，松手后再按 a
;; ============================================================================

;;; ============================================================
;;; 1. Basic Settings & UI（基础设置与界面体验）
;;; ============================================================

;; 关闭启动时的官方欢迎页，启动后直接进入空白的 *scratch* 缓冲区
(setq inhibit-startup-screen t)

;; 清空 *scratch* 缓冲区顶部默认自带的那几行英文提示文字
(setq initial-scratch-message nil)

;; 禁止 Emacs 编辑文件时自动生成 `文件名~` 这样的备份文件，保持目录整洁
(setq make-backup-files nil)

;; 仅在发生严重错误 (:error) 时才弹出警告窗口，忽略一般提示性警告，减少打扰
(setq warning-minimum-level :error)
;; 屏蔽 Emacs 31 加载旧第三方插件时弹出的“缺少 lexical-binding 声明”警告
(require 'warnings)
(add-to-list 'warning-suppress-types '(files missing-lexbind-cookie))
(add-to-list 'warning-suppress-log-types '(files missing-lexbind-cookie))

;; 优先使用 UTF-8 编码来读写文件，避免中文出现乱码
(prefer-coding-system 'utf-8)

;; 全局显示左侧行号（参数 1 表示开启，想关闭时改为 -1）
(global-display-line-numbers-mode 1)

;; 自动补全成对符号：输入 ( [ { " 时自动补上右半边
(electric-pair-mode 1)

;; 在底部状态栏（Mode Line）显示当前光标所在的“列号”
(column-number-mode 1)

;; 记录最近打开过的文件（之后可用 M-x recentf-open-files 快速重新打开）
(recentf-mode 1)

;; 开启 Emacs 内置的竖排模糊补全界面：
;; 按 M-x 搜命令或 C-x C-f 找文件时，候选项会竖着排列，且支持模糊输入筛选
(fido-vertical-mode 1)

;; 分屏布局撤销/重做：C-c ← 恢复上一个分屏布局，C-c → 前进
(winner-mode 1)

;; 按键提示插件 which-key（Emacs 30+ 已内置）：
;; 先用 fboundp 检查当前 Emacs 是否自带/安装了 which-key-mode，避免旧版本报错
(when (fboundp 'which-key-mode)
  ;; 按下快捷键前缀（例如 C-x 或 C-c）后停顿 0.5 秒，底部自动弹出后续可用按键提示
  (setq which-key-idle-delay 0.5)
  (which-key-mode 1))

;; 解锁内置文件管理器 (Dired) 中被默认禁用的 `a` 快捷键：
;; 在 Dired 里按 `a` 进入文件夹时，会直接复用当前缓冲区，避免每进一层就残留一个新缓冲区
(put 'dired-find-alternate-file 'disabled nil)

;; 把通过图形界面菜单 (M-x customize) 自动生成的配置单独存到 custom.el 中，
;; 防止 Emacs 自动往本文件 (init.el) 末尾追加杂乱代码
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
;; 启动时加载 custom.el；参数 'noerror 表示即使该文件目前还不存在也不要报错
(load custom-file 'noerror)

;;; ============================================================
;;; 2. Platform-Specific Fonts & Environment（跨平台字体与环境）
;;; ============================================================

;; --- Windows 平台专属配置 ---
;; 封装成函数，既支持普通启动，也支持 Daemon 后台模式（后台启动时尚未创建窗口，
;; `(display-graphic-p)` 为 nil，必须等客户端打开图形窗口后再设置字体）
(defun my/setup-windows-fonts ()
  "在 Windows 图形界面下设置默认英文字体与中文字体。"
  (when (display-graphic-p)
    ;; 设置默认英文字体为更纱黑体 Nerd 版（支持编程等宽与图标）
    ;; 注：`:height` 的单位是 1/10 磅，102 大约相当于 10.2pt 字号，觉得小可以调成 110 或 120
    (set-face-attribute 'default nil :family "Sarasa Term SC Nerd" :height 102)
    ;; 遍历中日韩相关字符集（日文假名、汉字、CJK 标点、注音），统一指定为更纱黑体，
    ;; 防止中文回退到系统默认字体导致中英文宽度不齐
    (dolist (charset '(kana han cjk-misc bopomofo))
      (set-fontset-font t charset (font-spec :family "Sarasa Term SC Nerd")))))

;; `eq system-type 'windows-nt` 判断当前是否为 Windows 系统
(when (eq system-type 'windows-nt)
  (if (daemonp)
      ;; 如果是 Daemon 后台模式，等每次客户端创建窗口后再应用字体
      (add-hook 'server-after-make-frame-hook #'my/setup-windows-fonts)
    ;; 如果是普通启动模式，直接应用字体
    (my/setup-windows-fonts))

  ;; 解决 Windows 下 M-x shell / project-shell 中文输出乱码：
  ;; 普通文件读写依然保持 UTF-8，仅在与 Windows cmd / cmdproxy 进程通信时使用 GBK 编码
  (modify-coding-system-alist 'process "[cC][mM][dD][pP][rR][oO][xX][yY]" '(gbk-dos . gbk-dos))
  (modify-coding-system-alist 'process "[cC][mM][dD]\\(\\.exe\\)?\\'" '(gbk-dos . gbk-dos))

  ;; 退出 Evil 插入模式或进入底部命令输入区（minibuffer）时，自动将 Windows 输入法切回英文，
  ;; 避免中文输入法在 Normal 模式和快捷键下误触
  (defun my/windows-ime-to-english ()
    "将 Windows 原生 IME 切换为英文状态。"
    (when (fboundp 'w32-set-ime-open-status)
      (w32-set-ime-open-status nil)))
  (add-hook 'evil-insert-state-exit-hook #'my/windows-ime-to-english)
  (add-hook 'minibuffer-setup-hook #'my/windows-ime-to-english))

;; --- macOS 平台专属配置 ---
;; macOS 在 Emacs 中的系统标识是 'darwin
(when (eq system-type 'darwin)
  ;; 让 macOS 默认中文字体放大 1.2 倍，与英文 Menlo 字体保持严格的 2:1 宽度比，
  ;; 解决 Org Agenda 标签、表格等中英混排对不齐的问题
  (when (display-graphic-p)
    (dolist (font '("PingFang SC" "Hiragino Sans GB" "STHeiti"))
      (add-to-list 'face-font-rescale-alist (cons font 1.2))))

  ;; macOS 从桌面图标启动 GUI Emacs 时，默认不会继承终端里的 PATH 环境变量。
  ;; 这里手动把 Homebrew 和 asdf 的可执行文件目录加进来，让 Emacs 能找到外部命令行工具和语言服务器
  (dolist (dir (list "/opt/homebrew/bin" (expand-file-name "~/.asdf/shims")))
    (when (file-directory-p dir)
      ;; `exec-path` 是 Emacs 自己查找外部程序用的路径列表
      (add-to-list 'exec-path dir)
      ;; `PATH` 是 Emacs 启动子进程（如终端、LSP 服务器）时传给系统的环境变量
      (unless (string-match-p (regexp-quote dir) (or (getenv "PATH") ""))
        (setenv "PATH" (concat dir ":" (getenv "PATH")))))))

;;; ============================================================
;;; 3. Package Management（插件包管理：ELPA / MELPA + use-package）
;;; ============================================================

;; 加载 Emacs 内置的包管理器 package.el（可用 M-x list-packages 浏览/安装插件）
(require 'package)
;; 添加 MELPA 软件源（Emacs 社区最大、最全的第三方插件仓库），末尾的 `t` 表示追加到源列表末尾
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; 加载 use-package（Emacs 29+ 内置的声明式插件管理宏，让每个插件的配置集中在一起）
;; 常用关键字：
;;   :ensure  是否自动从软件源下载安装（设为 nil 表示这是内置包，无需下载）
;;   :init    在插件加载【之前】执行的代码
;;   :config  在插件加载【之后】执行的代码
;;   :hook    进入某个模式时自动触发某个功能
;;   :bind    绑定快捷键
;;   :custom  配置插件的自定义变量
(require 'use-package)
;; 全局开启自动安装：凡是下面用 use-package 声明的第三方插件，本地没有时会自动下载安装
(setq use-package-always-ensure t)

;;; ============================================================
;;; 4. Vim Editing Mode（Vim 键位模式：Evil + Evil Collection）
;;; ============================================================

;; Evil：在 Emacs 中提供高度还原的 Vim 模态编辑体验（Normal / Insert / Visual 模式）
(use-package evil
  :init
  ;; 关闭 Evil 自带的非编辑区按键绑定，把位置让给下面的 evil-collection（官方文档要求）
  (setq evil-want-keybinding nil)
  ;; 使用 Emacs 28+ 原生的撤销/重做机制，让 Vim 的 `u`（撤销）和 `C-r`（重做）直接可用
  (setq evil-undo-system 'undo-redo)
  :config
  ;; 全局启用 Evil 模式
  (evil-mode 1))

;; Evil Collection：为 Dired、Help、Magit、Org 等大量 Emacs 内置和第三方界面统一适配 Vim 快捷键
(use-package evil-collection
  :after evil  ; 确保在 evil 加载完成后再加载本插件
  :config
  (evil-collection-init)
  ;; 修复在 Shell / Comint 终端缓冲区中，Evil 插入/普通模式下按回车只换行不执行命令的问题
  (with-eval-after-load 'comint
    (evil-define-key '(normal insert) comint-mode-map
      (kbd "RET") #'comint-send-input
      (kbd "<return>") #'comint-send-input)))

;;; ============================================================
;;; 5. Completion, LSP (Eglot) & TRAMP（补全、语言服务器与远程编辑）
;;; ============================================================

;; Company：弹出式代码自动补全插件（输入代码时弹出候选框，类似 VS Code 的自动提示）
(use-package company
  :init (global-company-mode)  ; 在所有缓冲区全局开启补全
  :config
  ;; 输入 1 个字符后就开始触发补全提示
  (setq company-minimum-prefix-length 1)
  ;; 将补全框右侧的类型/说明文字对齐显示，视觉更整齐
  (setq company-tooltip-align-annotations t)
  ;; 补全弹出延迟设为 0 秒（即打字时立即弹出，无卡顿感）
  (setq company-idle-delay 0.0)
  ;; 在候选项中按上下键到达末尾时，继续按会循环回到开头
  (setq company-selection-wrap-around t)
  ;; 优先把当前文件里已经出现过的词排在补全列表前面
  (setq company-transformers '(company-sort-by-occurrence)))

;; TRAMP：Emacs 内置的远程文件编辑工具（例如用 C-x C-f 打开 `/ssh:user@host:/path`）
;; `with-eval-after-load` 表示等真正用到 TRAMP 时再执行里面这行，不拖慢启动速度。
;; 将远程服务器自身的 PATH 加入 TRAMP 路径，以便远程编辑时自动找到服务器上的 elixir-ls 等工具
(with-eval-after-load 'tramp
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;; Eglot：Emacs 29+ 内置的 LSP（语言服务器协议）客户端
;; 提供定义跳转、实时语法报错、智能补全等现代 IDE 功能（支持 Python 与本地/远程 Elixir/HEEx）
(use-package eglot
  :ensure nil  ; 内置模块，无需从 MELPA 下载
  ;; 打开以下任意一种语言的模式时，自动启动 Eglot（*-ts-mode 为 Tree-sitter 语法解析模式）
  :hook ((python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (elixir-ts-mode . eglot-ensure)
         (heex-ts-mode . eglot-ensure))
  :custom
  ;; 当某种语言的最后一个文件被关闭后，自动关闭对应的语言服务器进程，节省内存
  (eglot-autoshutdown t)
  :config
  ;; 显式告诉 Eglot：在 Elixir / HEEx 模式下，启动名为 `elixir-ls` 的语言服务器
  (add-to-list 'eglot-server-programs
               '((elixir-ts-mode heex-ts-mode elixir-mode) . ("elixir-ls"))))

;;; ============================================================
;;; 6. Org-mode & Valign（大纲笔记、待办管理与表格对齐）
;;; ============================================================

;; Org-mode：Emacs 最著名的内置插件，集大纲笔记、待办事项 (TODO)、日程表与文档编写于一体
(use-package org
  :ensure nil  ; 内置模块，无需下载
  ;; 绑定全局快捷键：
  ;;   C-c a -> 打开日程总览 (Org Agenda)，查看所有待办与日程
  ;;   C-c c -> 打开快速捕获 (Org Capture)，随时随地一键记录待办或灵感
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :custom
  ;; Org 笔记存放的根目录：根据当前系统自动选择 Windows 或 macOS 对应的云盘路径
  (org-directory (if (eq system-type 'windows-nt)
                     "G:/我的云端硬盘/org"
                   (expand-file-name "~/gdrive/org")))
  ;; 日程总览 (org-agenda) 扫描的文件列表：这里设为扫描整个 org-directory 目录下的 .org 文件
  (org-agenda-files (list org-directory))
  ;; 默认的笔记/待办文件路径
  (org-default-notes-file (expand-file-name "todo.org" org-directory))
  ;; 配置按 C-c c 后弹出的快速记录模板：
  ;;   按 `w`：在 todo.org 的“工作”一级标题下追加一条 `** TODO` 任务
  ;;   按 `l`：在 todo.org 的“生活与个人”一级标题下追加一条 `** TODO` 任务
  ;;   注：模板中的 `%?` 表示打开后光标自动停在这里等你输入；`%U` 会自动插入当前日期时间
  (org-capture-templates
   '(("w" "工作" entry (file+headline "todo.org" "工作")
      "** TODO %?\n   %U\n")
     ("l" "生活与个人" entry (file+headline "todo.org" "生活与个人")
      "** TODO %?\n   %U\n"))))

;; Valign：解决中英文混排或变宽字体下，Org-mode 表格竖线对不齐的问题
(use-package valign
  ;; 仅在打开 Org 文件（进入 org-mode）时自动开启 valign-mode
  :hook (org-mode . valign-mode))

;;; ============================================================
;;; 7. Elixir & HEEx（Tree-sitter 语法高亮）
;;; ============================================================
;; Emacs 31 已内置 elixir-ts-mode 和 heex-ts-mode（基于 Tree-sitter 提供精准语法高亮）。
;; 提示：如果换到新电脑（如 macOS）后没有高亮，在 Emacs 里分别执行一次：
;;   M-x treesit-install-language-grammar RET elixir RET
;;   M-x treesit-install-language-grammar RET heex RET
;; 即可自动下载并编译对应的语法解析库。
(use-package elixir-ts-mode
  :ensure nil  ; Emacs 31 内置，无需从 MELPA 下载
  :mode (("\\.ex\\'" . elixir-ts-mode)
         ("\\.exs\\'" . elixir-ts-mode)
         ("mix\\.lock\\'" . elixir-ts-mode)))

(use-package heex-ts-mode
  :ensure nil  ; Emacs 31 内置，无需从 MELPA 下载
  :mode ("\\.heex\\'" . heex-ts-mode))

;;; init.el ends here
