;;; -*- lexical-binding: t -*-


;; ============================================
;; Emacs General Settings
;; ============================================

(setq inhibit-startup-screen t
      server-client-instructions nil
      ring-bell-function 'ignore
      make-backup-files nil
	  enable-recursive-minibuffers t
      gc-cons-threshold (* 100 1024 1024)
      read-process-output-max (* 1024 1024))

(custom-set-variables
 '(custom-enabled-themes '(wheatgrass))
 '(package-selected-packages nil))

(global-display-line-numbers-mode 1)
(cua-mode 1)


;; ============================================
;; Package Management (MELPA)
;; ============================================

(require 'package)
(require 'package-vc)
(require 'cl-lib)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/"))

(package-initialize)

(setq package-selected-packages
      '(use-package
        company
	vertico
        lsp-mode
        lsp-ui
        rustic
        vterm))

(unless (cl-every #'package-installed-p package-selected-packages)
  (package-refresh-contents)
  (mapc #'package-install package-selected-packages))

(require 'use-package)


;; ============================================
;; Completion
;; ============================================

;; Vertical completion
(use-package vertico
  :ensure t
  :custom
  (vertico-resize nil)
  (vertico-scroll-margin 0)
  :init
  (vertico-mode 1))

;; Show available keybindings
(which-key-mode 1)


;; ============================================
;; Emacs Server
;; ============================================

(require 'server)

(unless (server-running-p)
  (server-start))


;; ============================================
;; Emacs As An Application Launcher
;; ============================================

(use-package xdg-launcher
  :vc (:url "https://github.com/emacs-exwm/xdg-launcher"
	    :rev :newest))

(defun emacs-as-app-launcher (width height)
  (interactive)
  (let* ((frame
          (make-frame
           `((name . "emacs-as-app-launcher")
             (title . "emacs-as-app-launcher")
             (window-system . pgtk)
             (minibuffer . only)
             (auto-raise . t)
             (fullscreen . 0)
             (undecorated . t)
             (tool-bar-lines . 0)
             (menu-bar-lines . 0)
             (vertical-scroll-bars . nil)
             (internal-border-width . 4)
             (width . ,width)
             (height . ,height))))
         (abort-on-delete
          (lambda (deleted-frame)
            (when (eq deleted-frame frame)
              (when (active-minibuffer-window)
                (abort-recursive-edit))))))
    (unwind-protect
        (progn
          (add-hook 'delete-frame-functions abort-on-delete)
          (with-selected-frame frame
            (select-frame-set-input-focus frame)
            (let ((minibuffer-setup-hook
                   (cons
                    (lambda ()
                      (setq-local
                       vertico-count
                       (max 1
                            (1- (/ (window-body-height
                                    (active-minibuffer-window))
                                   (default-line-height)))))
                      )
                    minibuffer-setup-hook)))
              (let ((completion-ignore-case t))
		  (xdg-launcher-run-app)))))
      (remove-hook 'delete-frame-functions abort-on-delete)
      (when (frame-live-p frame)
        (delete-frame frame)))))


;; ============================================
;; Emacs As A Terminal
;; ============================================

(defun emacs-as-terminal ()
  (interactive)
  (set-frame-parameter nil 'tool-bar-lines 0)
  (set-frame-parameter nil 'menu-bar-lines 0)
  (set-frame-parameter nil 'vertical-scroll-bars nil)
  (set-frame-parameter nil 'horizontal-scroll-bars nil)
  (vterm (generate-new-buffer-name "*vterm*"))
  (setq-local mode-line-format nil)
  (display-line-numbers-mode -1)
  (add-hook 'vterm-exit-functions
            (lambda (&rest _)
              (delete-frame))
            nil t)
  (redraw-frame))


;; ============================================
;; Company (Code Completion)
;; ============================================

(use-package company
  :ensure t
  :init
  (global-company-mode 1)
  :config
  (setq company-idle-delay 0.0
        company-minimum-prefix-length 1))


;; ============================================
;; LSP Configuration
;; ============================================

(use-package lsp-mode
  :ensure t
  :commands (lsp lsp-deferred)
  :init
  (setq lsp-idle-delay 0.1
        lsp-enable-indentation nil
        lsp-enable-on-type-formatting nil)
  :hook
  (lsp-mode . lsp-enable-which-key-integration))


;; ============================================
;; LSP UI
;; ============================================

(use-package lsp-ui
  :ensure t
  :commands lsp-ui-mode)


;; ============================================
;; Rust Development (Rustic)
;; ============================================

(use-package rustic
  :ensure t
  :hook
  (rustic-mode . lsp-deferred)
  :bind
  (:map rustic-mode-map
        ("M-j" . lsp-ui-imenu)
        ("M-?" . lsp-find-references)
        ("C-c C-c a" . lsp-execute-code-action)
        ("C-c C-c r" . lsp-rename)
        ("C-c C-c q" . lsp-workspace-restart)
        ("C-c C-c Q" . lsp-workspace-shutdown)
        ("C-c C-c s" . lsp-rust-analyzer-status))
  :config
  ;; Format Rust code on save
  (setq rustic-format-on-save t
        rustic-format-trigger 'on-save

        ;; Use lsp-mode instead of eglot
        rustic-lsp-client 'lsp-mode))


;; ============================================
;; Custom Faces
;; ============================================

(custom-set-faces)
