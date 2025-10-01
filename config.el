;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

(setq doom-font (font-spec :size 23))


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Org-mode list behavior: RET creates new item, C-RET continues current item
(after! org
  (map! :map org-mode-map
        :i "RET"        #'org-insert-heading     ; RET creates new list item
        :i "C-RET"      #'org-return))  ; C-RET continues current item

;; LaTeX preview keybinding and size
(after! org
  ;; Increase LaTeX preview image size
  (setq org-format-latex-options
        (plist-put org-format-latex-options :scale 2)))

;; CDLaTeX configuration
(after! org
  (add-hook 'org-mode-hook #'org-cdlatex-mode))

;; Mermaid support
(after! ob-mermaid
  ;; Enable mermaid in org-babel
  (org-babel-do-load-languages
   'org-babel-load-languages
   (append org-babel-load-languages
           '((mermaid . t))))
  
  ;; Set mermaid executable path (adjust if needed)
  (setq ob-mermaid-cli-path "mmdc"))

;; Keybinding to toggle between LaTeX and Mermaid preview
(defun my/toggle-preview ()
  "Toggle between LaTeX preview and inline image display for mermaid blocks."
  (interactive)
  (cond
   ;; If we're in a mermaid source block, execute it
   ((and (org-in-src-block-p)
         (string= (org-element-property :language (org-element-at-point)) "mermaid"))
    (org-babel-execute-src-block))
   ;; Otherwise do LaTeX preview
   (t (org-latex-preview))))

(map! :leader
      :desc "Preview (LaTeX/Mermaid)" "l" #'my/toggle-preview)

;; Org-roam configuration with Projectile integration
(after! org-roam
  (setq org-roam-database-connector 'sqlite-builtin)
  (setq org-roam-completion-everywhere t)
  
  ;; Function to determine org-roam directory based on projectile project
  (defun my/org-roam-project-directory ()
    "Get org-roam directory for current projectile project."
    (if (projectile-project-p)
        (expand-file-name "org-roam/" (projectile-project-root))
      "~/org-roam/"))
  
  ;; Function to get database path for current project
  (defun my/org-roam-project-database ()
    "Get org-roam database path for current projectile project."
    (if (projectile-project-p)
        (expand-file-name "org-roam.db" (my/org-roam-project-directory))
      (expand-file-name "org-roam.db" "~/org-roam/")))
  
  ;; Function to setup org-roam for current project
  (defun my/org-roam-setup-project ()
    "Setup org-roam directory and database for current project."
    (interactive)
    (let ((roam-dir (my/org-roam-project-directory))
          (roam-db (my/org-roam-project-database)))
      ;; Create directory if it doesn't exist
      (unless (file-directory-p roam-dir)
        (make-directory roam-dir t))
      ;; Set org-roam variables globally for the session
      (setq org-roam-directory roam-dir)
      (setq org-roam-db-location roam-db)
      ;; Restart org-roam if it was running
      (when (bound-and-true-p org-roam-db-autosync-mode)
        (org-roam-db-autosync-mode -1)
        (org-roam-db-autosync-mode 1))
      ;; Sync database
      (org-roam-db-sync)
      (message "Org-roam setup for project: %s" roam-dir)))
  
  ;; Override org-roam-directory to always return project-specific directory
  (defun my/org-roam-directory-advice (&rest _)
    "Always return the current project's org-roam directory."
    (my/org-roam-project-directory))
  
  ;; Advise org-roam functions to use project directory
  (advice-add 'org-roam-directory :override #'my/org-roam-directory-advice)
  
  ;; Hook to automatically setup org-roam when switching projects
  (add-hook 'projectile-after-switch-project-hook #'my/org-roam-setup-project)
  
  ;; Also setup when opening org files in a project
  (add-hook 'org-mode-hook 
            (lambda ()
              (when (projectile-project-p)
                (my/org-roam-setup-project))))
  
  ;; Set default org-roam directory and ensure it exists
  (setq org-roam-directory "~/org-roam/")
  (unless (file-directory-p org-roam-directory)
    (make-directory org-roam-directory t))
  
  ;; Create capture templates
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?"
           :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n")
           :unnarrowed t)))
  
  ;; Setup org-roam database
  (org-roam-db-autosync-mode))

;; Key bindings for org-roam
(map! :leader
      (:prefix ("n r" . "roam")
       :desc "Find node" "f" #'org-roam-node-find
       :desc "Insert node" "i" #'org-roam-node-insert
       :desc "Capture node" "c" #'org-roam-capture
       :desc "Show graph" "g" #'org-roam-graph
       :desc "Toggle buffer" "r" #'org-roam-buffer-toggle
       :desc "Setup project roam" "s" #'my/org-roam-setup-project))

;; Flex support - use c-mode for .l files
(add-to-list 'auto-mode-alist '("\\.l\\'" . c-mode))

;; UV project support
(after! python
  ;; Function to detect and setup uv project
  (defun my/setup-uv-project ()
    "Setup Python environment for UV projects."
    (when (locate-dominating-file default-directory "pyproject.toml")
      (let ((uv-python (string-trim (shell-command-to-string "uv run which python 2>/dev/null || echo ''"))))
        (when (and (not (string-empty-p uv-python))
                   (file-executable-p uv-python))
          ;; Set python interpreter
          (setq-local python-shell-interpreter uv-python)
          (setq-local lsp-pyls-server-command (list "uv" "run" "pylsp"))
          (setq-local lsp-pylsp-server-command (list "uv" "run" "pylsp"))
          
          ;; Check if pylsp is available in uv environment
          (let ((pylsp-check (shell-command-to-string "uv run python -c 'import pylsp' 2>/dev/null; echo $?")))
            (when (not (string-match "^0" pylsp-check))
              (when (y-or-n-p "Python LSP server not found in UV environment. Install it?")
                (shell-command "uv add --dev python-lsp-server")
                (message "Python LSP server installed. Please restart LSP with M-x lsp-restart-workspace"))))
          
          (message "UV Python environment configured: %s" uv-python)))))
  
  ;; Auto-setup uv projects
  (add-hook 'python-mode-hook #'my/setup-uv-project)
  
  ;; Custom function to run Python scripts with uv
  (defun my/python-run-with-uv ()
    "Run current Python file using uv run."
    (interactive)
    (if (locate-dominating-file default-directory "pyproject.toml")
        (let ((file (buffer-file-name)))
          (if file
              (compile (format "uv run python %s" (shell-quote-argument file)))
            (message "Buffer not visiting a file")))
      (message "Not in a uv project (no pyproject.toml found)")))
  
  ;; Override quickrun for Python in uv projects
  (after! quickrun
    (quickrun-add-command "python/uv"
      '((:command . "uv")
        (:exec    . "%c run python %s")
        (:description . "Run Python with uv"))
      :mode 'python-mode)
    
    ;; Auto-select uv runner for uv projects
    (defun my/quickrun-python-uv-advice (orig-fun &rest args)
      "Use uv runner in uv projects."
      (if (and (eq major-mode 'python-mode)
               (locate-dominating-file default-directory "pyproject.toml"))
          (let ((quickrun-option-cmd-alist 
                 (cons '("python" . "python/uv") quickrun-option-cmd-alist)))
            (apply orig-fun args))
        (apply orig-fun args)))
    
    (advice-add 'quickrun :around #'my/quickrun-python-uv-advice)))
