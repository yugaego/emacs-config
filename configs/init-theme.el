;;; init-theme.el --- Configure a theme   -*- lexical-binding: t -*-

;;; Load and enable default theme

(defvar yet-theme-default-dark (if (boundp 'yet-auto-dark-themes)
                             (caar yet-auto-dark-themes)
                             'misterioso))

(defvar yet-theme-default-light (if (boundp 'yet-auto-dark-themes)
                             (caadr yet-auto-dark-themes)
                             'adwaita))

(load-theme yet-theme-default-dark t t)
(load-theme yet-theme-default-light t t)

(defun yet-theme-customize-misterioso ()
  "Customize dark theme 'misterioso if it is enabled."
  (when (eq (car custom-enabled-themes) 'misterioso)
    (let ((class '((class color) (min-colors 4096)))
          (modeline-font (format "Monospace-%s"
                                 (if (boundp 'yet-font-size)
                                     yet-font-size "17"))))
      (custom-theme-set-faces
       'misterioso
       `(cursor ((,class (:background "#fff"))))
       `(header-line
         ((,class (:foreground "SlateGray3" :background "#354555"))))
       `(mode-line
         ((,class
           (:foreground "SkyBlue2" :background "#455565" :font ,modeline-font))))
       `(mode-line-buffer-id
         ((,class (:weight bold :slant italic))))
       `(mode-line-highlight ((,class (:foreground "SkyBlue3"))))
       `(mode-line-inactive
         ((,class
           (:foreground "SkyBlue4" :background "#304050" :font ,modeline-font))))
       `(mode-line-emphasis ((,class (:foreground "#74af68"))))

       `(diff-file-header ((,class (:background "#455565"))))
       `(diff-header ((,class (:background "#304050"))))
       `(diff-hunk-header ((,class (:background "#3a4a5a"))))
       `(diff-added ((,class (:background "#334433"))))
       `(diff-removed ((,class (:background "#443333"))))
       `(diff-changed ((,class (:background "#444433"))))
       `(diff-refine-added ((,class (:background "#336633"))))
       `(diff-refine-removed ((,class (:background "#663333"))))
       `(diff-refine-changed ((,class (:background "#666633"))))
       `(diff-hl-change ((,class (:foreground "#666633" :background "#444433"))))
       `(diff-hl-dired-change
         ((,class (:foreground "#666633" :background "#2d3743"))))

       `(show-paren-match ((,class (:background "SkyBlue4"))))
       `(show-paren-mismatch ((,class (:background "#ff4242"))))

       `(compilation-error ((,class (:foreground "#ff4242"))))
       `(compilation-info ((,class (:foreground "#74af68"))))
       `(compilation-warning ((,class (:foreground "#ffad29"))))

       `(line-number ((,class (:foreground "LightSteelBlue4"))))
       `(line-number-current-line
         ((,class (:foreground "LightSteelBlue1" :background "#405060")))))

      (when (facep 'bookmark-face)
        (custom-theme-set-faces
         'misterioso
         `(bookmark-face
           ((,class (:background "#2d3743" :foreground "#ffad29"))))))

      (when (facep 'rust-ampersand-face)
        (custom-theme-set-faces
         'misterioso
         `(rust-ampersand-face
           ((,class (:foreground "#dcdcb4"))))))

      (when (facep 'eglot-highlight-symbol-face)
        (custom-theme-set-faces
         'misterioso
         `(eglot-highlight-symbol-face
           ((,class (:background "#405060"))))))

      (enable-theme 'misterioso))))

(defun yet-theme-customize-adwaita ()
  "Customize light theme 'adwaita if it is enabled."
  (when (eq (car custom-enabled-themes) 'adwaita)
    (let ((class '((class color) (min-colors 4096))))
      (custom-theme-set-faces
       'adwaita
       `(diff-added
         ((,class
           (:bold t :foreground "#4E9A06" :background "#D9E9CC"))))
       `(diff-removed
         ((,class
           (:bold t :foreground "#F5666D" :background "#FBE5E8"))))
       `(diff-refine-added
         ((,class
           (:bold t :foreground "#4E9A06" :background "#BBD8A7"))))
       `(diff-refine-removed
         ((,class
           (:bold t :foreground "#F5666D" :background "#F6CCD2")))))

      (enable-theme 'adwaita))))


;;; Auto-switch a theme to system's mode

(require 'auto-dark)

(setq auto-dark-allow-osascript (eq system-type 'darwin)
      auto-dark-themes (or (and (boundp 'yet-auto-dark-themes)
                                yet-auto-dark-themes)
                           `((,yet-theme-default-dark)
                             (,yet-theme-default-light))))

(add-hook 'auto-dark-dark-mode-hook 'yet-theme-customize-misterioso)
(add-hook 'auto-dark-light-mode-hook 'yet-theme-customize-adwaita)

(auto-dark-mode 1)


;; Reset auto-dark state after desktop-save restores theme.
;; auto-dark-mode initializes first and records
;; the system's current appearance state.
;; desktop-save-mode then restores the stale theme
;; from the previous session.
;; Since the recorded state already matches
;; the system's state, auto-dark-mode skips toggling
;; to the correct theme on subsequent polls.
(add-hook 'desktop-after-read-hook
          (lambda ()
            (setq auto-dark--last-dark-mode-state 'unknown)
            (auto-dark--check-and-set-dark-mode)))


;;; *Palette*

;; SlateGray4 SlateGray3 SlateGray2 SlateGray1 SlateGray

;; LightSlateGray

;; LightSteelBlue4 LightSteelBlue3 LightSteelBlue2 LightSteelBlue1 LightSteelBlue

;; LightBlue4 LightBlue3 LightBlue2 LightBlue1 LightBlue

;; LightSkyBlue4 LightSkyBlue3 LightSkyBlue2 LightSkyBlue1 LightSkyBlue

;; SkyBlue4 SkyBlue3 SkyBlue2 SkyBlue1 SkyBlue

;; SteelBlue4 SteelBlue3 SteelBlue2 SteelBlue1 SteelBlue

;; #212933 #203040 #2d3743 #304050 #354555 #3a4a5a #405060 #455565

;; #e1e1e0 #dcdcb4

;; #334433 #336633

;; #444433 #666633

;; #443333 #663333 #cf5555

;;; misterioso font-lock colors

;; #ff4242 #e67128 #ffad29 #dbdb95 #74af68

;; #008b8b #23d7d7 #00ede1 #34cae2

;;; See also `$emacsSourceDir/etc/themes/misterioso-theme.el'.
