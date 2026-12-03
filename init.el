
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file :no-error-if-file-is-missing)

(require 'package)
(package-initialize)

(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))

(add-to-list 'display-buffer-alist
             '("\\`\\*\\(Warnings\\|Compile-Log\\)\\*\\'"
               (display-buffer-no-window)
               (allow-no-window . t)))

(add-to-list 'load-path "/home/kirsche/.emacs.d/elisp/transient-podman")
(require 'transient-podman)

(add-to-list 'load-path (expand-file-name "elisp" user-emacs-directory))
(require 'my-functions)
(require 'my-display)
(require 'lang-common)
(require 'lang-python)
(require 'lang-web)
(require 'lang-yaml)
(require 'lang-nim)

(load-file (locate-user-emacs-file "keybindings.el"))

(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))

(use-package which-key
  :ensure t
  :config
  (which-key-mode))

(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode))

(use-package dired
  :ensure nil
  :commands (dired)
  :hook
  ((dired-mode . dired-hide-details-mode)
   (dired-mode . hl-line-mode))
  :config
  (setq dired-listing-switches "-l"))

(use-package dired-subtree
  :ensure t
  :after dired
  :bind
  (:map dired-mode-map
    ("<tab>" . dired-subtree-toggle)
    ("TAB" . dired-subtree-toggle)
    ("<backtab>" . dired-subtree-remove)
    ("S-TAB" . dired-subtree-remove))
  :config
  (setq dired-subtree-use-backgrounds nil))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode-hook . rainbow-delimiters-mode))

(use-package paren
  :ensure nil
  :hook (prog-mode-hook . show-paren-mode))

(use-package dumb-jump
  :ensure t
  :custom
  (dumb-jump-prefer-searcher 'rg)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate))

(use-package magit
  :ensure t
  :bind (("C-x g" . magit-status)))

(use-package multiple-cursors
  :ensure t
  :bind
  (:map global-map
	("C-S-c C-S-c" . mc/edit-lines)
	("C->" . mc/mark-next-like-this)
	("C-<" . mc/mark-previous-like-this)
	("C-c C-<" . mc/mark-all-like-this)))

(use-package icomplete
  :ensure nil
  :hook ((after-init . fido-mode)
         (after-init . fido-vertical-mode))
  :bind (:map icomplete-minibuffer-map
              ("C-j" . icomplete-force-select))
  :custom
  (completion-styles '(substring initials flex))
  (completion-category-defaults nil)
  (completion-cycle-threshold 3)
  (icomplete-compute-delay 0))

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "pandoc")
  :config
  (setq markdown-header-scaling t)
  (add-to-list 'auto-mode-alist '("\\.\\(?:md\\|markdown\\|mkd\\|mdown\\|mkdn\\|mdwn\\)\\'" . markdown-mode)))

(use-package denote
  :ensure t
  ;; Fontify Denote file names in Dired, but only inside the directories
  ;; listed in `denote-dired-directories'.
  :hook (dired-mode . denote-dired-mode-in-directories)
  :bind
  (("C-c n n" . denote)
   ("C-c n c" . denote-region)
   ("C-c n N" . denote-type)
   ("C-c n r" . denote-rename-file)
   ("C-c n R" . denote-rename-file-using-front-matter)
   ("C-c n i" . denote-link)
   ("C-c n I" . denote-add-links)
   ("C-c n b" . denote-backlinks)
   ("C-c n d" . denote-dired)
   ("C-c n g" . denote-grep)
   ("C-c n f" . denote-open-or-create)
   ("C-c n k" . denote-rename-file-keywords))
  :custom
  (denote-directory (expand-file-name "~/denote/"))
  (denote-dired-directories (list denote-directory))
  ;; Markdown notes with YAML front matter by default.
  (denote-file-type 'org)
  ;; Ask for a title and keywords; everything else is derived.
  (denote-prompts '(title keywords template))
  ;; Keyword completion offers these plus whatever already exists on disk.
  (denote-known-keywords '("emacs" "linux" "python" "work" "software-development" "blog"))
  (denote-infer-keywords t)
  (denote-sort-keywords t)
  (denote-excluded-directories-regexp "\\`\\(\\.git\\|\\.stversions\\|attachments\\)\\'")
  ;; Use Org's calendar picker whenever a date is requested.
  (denote-date-prompt-use-org-read-date t)
  ;; Don't save or kill note buffers behind our back.
  (denote-save-buffers nil)
  (denote-kill-buffers nil)
  :config
  (make-directory denote-directory :parents)
  ;; Buffer names become the note title instead of the long file name.
  (denote-rename-buffer-mode 1)
  ;; blog template for ox-hugo
  (setq denote-templates
	'((blog . (concat
		   "#+hugo_base_dir: /home/kirsche/codebase/blog/\n"
		   "#+hugo_section: posts\n"
		   "#+hugo_bundle: \n"
		   "#+hugo_draft: true\n\n")))))

(use-package ox-hugo
  :ensure t
  :after ox)

;; Diagrams in Org: PlantUML via Babel.  Default output is Unicode art in
;; the buffer so C-c C-c works in a terminal.  For a blog/PDF export, add
;; e.g. `:file fig.svg :results file' on that block instead.
;;
;; Needs the `plantuml' executable (and Graphviz/`dot' for most non-sequence
;; diagram types).  Java is already enough to run the JAR if you point
;; `org-plantuml-jar-path' at it and set `org-plantuml-exec-mode' to `jar'.
(use-package plantuml-mode
  :ensure t
  :mode "\\.puml\\'"
  :custom
  (plantuml-default-exec-mode 'executable))

(use-package ob-plantuml
  :ensure nil
  :after org
  :custom
  (org-plantuml-exec-mode 'plantuml)
  (org-plantuml-args '("-headless"))
  :config
  (add-to-list 'org-src-lang-modes '("plantuml" . plantuml))
  (setq org-babel-default-header-args:plantuml
        '((:results . "verbatim replace")
          (:exports . "results")))
  (org-babel-do-load-languages
   'org-babel-load-languages
   (seq-uniq (append org-babel-load-languages '((plantuml . t)))
             (lambda (a b) (eq (car a) (car b)))))
  ;; Skip the "evaluate this code block?" prompt for PlantUML only.
  (setq org-confirm-babel-evaluate
        (let ((previous org-confirm-babel-evaluate))
          (lambda (lang body)
            (cond ((string= lang "plantuml") nil)
                  ((functionp previous) (funcall previous lang body))
                  (t previous)))))
  (advice-add 'org-babel-execute:plantuml
              :around #'my/org-babel-execute:plantuml-unicode)
  ;; TTY: chafa over file-link results.  Toggle with C-c C-x C-v.
  (advice-add 'org-link-preview-file :around #'my/org-link-preview-file)
  (add-hook 'org-babel-after-execute-hook #'my/org-babel-tty-preview-images))

(use-package org-capture
  :ensure nil
  :bind ("C-c c" . org-capture)
  :config
  ;; `denote-org-capture' is autoloaded, so this needs no denote at load
  ;; time.  It runs before the target below is resolved: it prompts per
  ;; `denote-prompts', returns the front matter as the template body, and
  ;; leaves the new file name in `denote-last-path'.  Captures are always
  ;; .org regardless of `denote-file-type' -- org-capture needs Org syntax.
  (add-to-list 'org-capture-templates
               '("n" "Denote note" plain
                 (file denote-last-path)
                 #'denote-org-capture
                 :no-save t
                 :immediate-finish nil
                 :kill-buffer t
                 :jump-to-captured t)))

(use-package eat
  :ensure t
  :hook (eshell-load . eat-eshell-mode)
  :bind ("C-c t" . eat-project))

(use-package csv-mode
  :ensure t
  :mode ("\\.csv\\'" . csv-mode)
  :hook (csv-mode . csv-align-mode))

(use-package fzf
  :ensure t
  :init
  (bind-keys :prefix "C-x f"
	     :prefix-map fzf-prefix-map
	     ("f" . fzf-find-file)
	     ("s" . fzf-git-grep))
  :config
  (setq fzf/args "-x --color bw --print-query --margin=1,0 --no-hscroll"
        fzf/executable "fzf"
        fzf/git-grep-args "-i --line-number %s"
	fzf/grep-command "rg --no-heading -nH"
        fzf/position-bottom t
        fzf/window-height 15))

(use-package standard-themes
  :ensure t
  :init
  ;; Used on graphical frames only; terminal frames get modus-vivendi.
  ;; See `my/theme-graphic' / `my/theme-tty' in elisp/my-display.el.
  (my/enable-theme))

(use-package undo-fu
  :ensure t
  :config
  (global-unset-key (kbd "C-z"))
  (global-set-key (kbd "C-z")   'undo-fu-only-undo)
  (global-set-key (kbd "C-S-z") 'undo-fu-only-redo))

(use-package treesit-fold
  :ensure t)

(use-package magit-gh
  :ensure nil
  :load-path "~/codebase/magit-gh"
  :after magit
  :demand t)

;; To be run
;; (mapc #'treesit-install-language-grammar (mapcar #'car treesit-language-source-alist))
