;;; early-init.el --- 早期初始化配置 -*- lexical-binding: t; -*-
;;
;; 【新手说明】
;; 1. 什么是 early-init.el？
;;    Emacs 27 及以上版本在加载主配置 init.el【之前】、且在创建图形界面窗口【之前】，
;;    会先自动加载本文件。因此这里最适合放“隐藏工具栏/滚动条”等界面初始化设置。
;; 2. 文件第一行的 `lexical-binding: t` 是什么？
;;    开启“词法作用域”，可以让 Emacs Lisp 代码运行更快、变量作用域更符合现代编程习惯。
;; 3. 注释约定：
;;    Emacs Lisp 中以分号 `;` 开头的内容都是注释（不会被执行），常见习惯是
;;    `;;;` 用于大标题，`;;` 用于整行说明，`;` 用于行尾简短说明。

;; 禁止 Emacs 在修改字体、隐藏工具栏等操作时自动重算并缩放窗口大小。
;; 好处：加快启动速度，避免启动瞬间窗口尺寸跳动或底部出现黑边。
;; 注：`setq` 用于给变量赋值；`t` 表示“真/开启”，`nil` 表示“假/关闭”。
(setq frame-inhibit-implied-resize t)

;; 在创建初始窗口之前，直接把“关闭顶部工具栏”和“关闭右侧滚动条”写入默认窗口属性。
;; 注：在 Emacs 术语中，frame 指操作系统的一个窗口，window 指 Emacs 内部的分屏窗格。
;; `(tool-bar-lines . 0)` 表示工具栏行数为 0（即隐藏工具栏）。
(push '(tool-bar-lines . 0) default-frame-alist)

;; `(vertical-scroll-bars)` 省略了值，等价于 `(vertical-scroll-bars . nil)`，即隐藏垂直滚动条。
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
