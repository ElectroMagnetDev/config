(setenv "PATH" (concat (getenv "PATH") ":~/.cargo/bin"))
(add-to-list 'exec-path "~/.cargo/bin")
(cua-mode t)
(set-frame-font "Victor Mono-14" nil t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(tool-bar-mode -1)
(setq scroll-conservatively most-positive-fixnum)
(global-display-line-numbers-mode 1)
(setq font-lock-maximum-decoration t)
(global-font-lock-mode 1)

(defvar elpaca-installer-version 0.11)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-repos-directory (expand-file-name "repos/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca--activate-package)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-repos-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
                                                      (list (format "--depth=%d" depth) "--no-single-branch"))
                                                  ,(plist-get order :repo) ,repo))))
                  ((zerop (call-process "git" nil buffer t "checkout"
                                        (or (plist-get order :ref) "--"))))
                  (emacs (concat invocation-directory invocation-name))
                  ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                        "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                  ((require 'elpaca))
                  ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

(setq package-enable-at-startup nil)

(elpaca elpaca-use-package
  (elpaca-use-package-mode))

(use-package auctex
  :ensure t
  :config
  (add-hook 'LaTeX-mode-hook 'TeX-PDF-mode))

  (use-package evil
    :ensure t
    :demand t
    :config
    (evil-ex-define-cmd "d" 'dirvish)
    (evil-mode 1))

  (use-package ample-theme
    :ensure t
    :config
    (load-theme 'ample t t)
    (enable-theme 'ample))

  (use-package smartparens
    :ensure t
    :config
    (require 'smartparens-config)
    (smartparens-global-mode 1)
    (show-smartparens-global-mode 1))

  (use-package dirvish 
    :ensure t)

  (use-package corfu
    :ensure t
    :config
    (setq corfu-auto t
	  corfu-auto-delay 0.01
	  corfu-auto-prefix 0.01)
    (global-corfu-mode 1)
    (corfu-popupinfo-mode))

  (use-package svg-lib
    :ensure t)

  (use-package kind-icon
    :ensure t
    :after corfu svg-lib
    :config
    (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter))

  (use-package flycheck
    :ensure t
    :config
    (add-hook 'after-init-hook #'global-flycheck-mode))

  (use-package aggressive-indent
    :ensure t
    :config
    (global-aggressive-indent-mode 1))

					; programming modes
  (use-package rust-mode
    :ensure t
    :config
    (setq rust-mode-treesitter-derive t)
    (add-hook 'rust-mode-hook 'eglot-ensure))

					;(setq eglot-server-programs
					;      '((csharp-mode . ("csharp-ls"))))

  (add-hook 'c-mode-hook 'eglot-ensure)
  (add-hook 'c++-mode-hook 'eglot-ensure)
  (add-hook 'csharp-mode-hook 'eglot-ensure)
(add-hook 'python-mode-hook 'eglot-ensure)
