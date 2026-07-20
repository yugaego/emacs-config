;;; init-org.el --- Org: mode for text markup and planning   -*- lexical-binding: t -*-

(require 'org)

(setq org-startup-truncated nil        ; Show lines in full.
      org-startup-folded nil           ; Open org files with the items expanded.
      org-support-shift-select 'always); Force enable shift-selection.

(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (js . t)
     (latex . t)
     (python . t)
     (shell . t)
     (dot . t))))

(add-to-list 'org-src-lang-modes '("dot" . graphviz-dot))

(defun yet-goto-line-org-reveal (&rest _)
  "Reveal the current point in Org buffers after `goto-line'."
  (when (and (derived-mode-p 'org-mode)
             (org-fold-folded-p))
    (org-fold-show-context 'minimal)))

(advice-add 'goto-line :after #'yet-goto-line-org-reveal)

;; Enlarge LaTeX preview.
(plist-put org-format-latex-options :scale 1.5)

(setopt org-highlight-latex-and-related '(latex))

(defun yet-org-mode ()
  (electric-indent-local-mode -1)
  (goto-address-mode 1)
  (auto-fill-mode 1))

(add-hook 'org-mode-hook 'yet-org-mode)


;;; Export settings (common)

(require 'ox)

(setq org-export-allow-bind-keywords t  ; Enables #+BIND
      org-export-with-broken-links 'mark
      org-export-headline-levels 5)     ; See `org-html-toplevel-hlevel'

(defun yet-org-export-to-tmp-dir
    (orig-fun extension &optional subtreep pub-dir)
  "A piece of advice for function `org-export-output-file-name'.
Sets PUB-DIR to a directory for temporary files."
  (unless pub-dir
    (setq pub-dir (temporary-file-directory)))
  (apply orig-fun extension subtreep pub-dir nil))

(defun yet-org-export-output-file-name-toggle (&optional arg)
  "Toggles advice `yet-org-export-to-tmp-dir'.
When added, `org-export-output-file-name' uses directory for temporary
files. With prefix ARG, the advice is always enabled."
  (interactive "P")
  (if (or arg (not (advice-member-p
                    'yet-org-export-to-tmp-dir
                    'org-export-output-file-name)))
      (progn
        (message "Org export to tmp dir is enabled.")
        (advice-add
         'org-export-output-file-name
         :around
         'yet-org-export-to-tmp-dir))
    (progn
      (message "Org export to tmp dir is disabled.")
      (advice-remove
       'org-export-output-file-name
       'yet-org-export-to-tmp-dir))))

(yet-org-export-output-file-name-toggle 1)

(define-key org-mode-map
            (kbd "C-c o e")
            'yet-org-export-output-file-name-toggle)


;;; Export settings for HTML backend

(require 'ox-html)

(setq org-html-doctype "html5"
      org-html-html5-fancy t
      ;; org-html-self-link-headlines t
      org-html-prefer-user-labels t)

(when (boundp 'org-html-validation-link)
  (setq org-html-validation-link nil))


(require 'htmlize)

(with-eval-after-load 'htmlize
  (setq htmlize-html-charset "utf-8")
  (setq htmlize-convert-nonascii-to-entities nil))

;;; Enable ox-extra add-on provided by the org-contrib package.

(require 'ox-extra)
(ox-extras-activate '(ignore-headlines))

;;; Links handling

(with-eval-after-load 'org-id
  (when (boundp 'org-id-link-to-org-use-id)
    (setq org-id-link-to-org-use-id 'use-existing))

  (define-key org-mode-map (kbd "C-c o l") #'org-store-link))

(setq org-return-follows-link t)


;;; Per-project publishing settings loader

(when (boundp 'yet-publishing-projects)

  (defun yet-load-publishing-config (feature filename)
    "Load FEATURE for publishing setup from FILENAME."
    (unless (featurep feature)
      (when (file-exists-p filename)
        (load filename))))

  (dolist (project yet-publishing-projects)
    (let* ((name (car project))
           (feature (intern (format "yet-publish-%s" name)))
           (project-dir (file-name-as-directory
                         (expand-file-name (cdr project))))
           (filename (expand-file-name
                      (format "%s.el" feature) project-dir)))

      (dir-locals-set-class-variables
       feature
       `((nil . ((eval . (yet-load-publishing-config
                          ',feature ,filename))
                 (org-publish-timestamp-directory
                  . ,(expand-file-name ".org-timestamps/"
                                       project-dir))))))

      (dir-locals-set-directory-class project-dir feature)

      (add-to-list 'safe-local-variable-directories project-dir))))


;;; Indentation

;; Do not indent after headlines.
(setq org-adapt-indentation nil)

;; Remap to work closer to the programming modes indentation.
;; In the lists ('electric-indent-mode' disabled by 'org-mode-hook'):
;; - `C-j' starts a new line.
;; - `RET' adds a child item.
;; - `M-RET' adds a sibling.
(define-key org-mode-map (kbd "RET") #'org-return-and-maybe-indent)
(define-key org-mode-map (kbd "C-j") #'org-return)

;;; Default indentation

;; With 'electric-indent-mode' DISABLED, in the lists:
;; - `RET' starts a new line.
;; - `C-j' adds a child item.
;; - `M-RET' adds a sibling.

;; With 'electric-indent-mode' ENABLED, in the lists:
;; - `C-j' starts a new line.
;; - `RET' adds a child item.
;; - `M-RET' adds a sibling.


;; Do not insert unexpected newlines.
(setq org-blank-before-new-entry '(((heading . nil)
                                    (plain-list-item . nil))))


(defun yet-org-unfill (&optional region)
  "Unfill element at point or elements of active region.

This function only applies to comment blocks, comments, example blocks and
paragraphs.

The REGION argument is non-nil, unfill each of the elements in the active
region.

For more details, see function `org-fill-paragraph'."
  (interactive (progn (barf-if-buffer-read-only) '(t)))
  (let ((fill-column (point-max)))
    (org-fill-paragraph nil region)))

(define-key global-map (kbd "C-M-q") 'yet-org-unfill)


;;; Disable confusing org-mode keybindings

(when (and (boundp 'yet-org-noob) yet-org-noob)
  (define-key org-mode-map (kbd "M-<left>") #'left-word)
  (define-key org-mode-map (kbd "M-<right>") #'right-word)
  (define-key org-mode-map (kbd "M-<up>") nil)
  (define-key org-mode-map (kbd "M-<down>") nil))


;;; Org-mode time tracking

(require 'org-clock)

(setq org-clock-idle-time 15
      org-clock-clocktable-default-properties '(:maxlevel 4)
      org-clock-total-time-cell-format "*%s*")

;; Save the running clock when Emacs is closed.
(setq org-clock-persist 'history)
(org-clock-persistence-insinuate)

(require 'org-duration)
(setq org-duration-format 'h:mm)

