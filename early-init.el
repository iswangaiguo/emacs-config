;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-

;; 在创建初始 GUI 窗口前禁用工具栏和滚动条，避免启动时窗口闪动或底部出现黑边
(setq frame-inhibit-implied-resize t)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
