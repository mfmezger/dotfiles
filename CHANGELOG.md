# Changelog

All notable changes to this dotfiles repository will be documented in this file.

## v1.1.0 (2026-12-22)

### Feat

- **zsh**: prefer prek and fall back to pre-commit

### Fix

- **ubuntu**: install delta for the linked git config

### Perf

- **zsh**: load abbreviations from a zsh-abbr user file

## v1.0.0 (2026-12-21)

### Feat

- **macos**: summarize setup and skip redundant installer actions
- **macos**: show live Homebrew downloads with gold progress bars
- **macos**: style the installer with the Mayu palette
- **macos**: enable copy on selection in Rex

### Fix

- **zsh**: auto-confirm Homebrew upgrades in macOS update

## v0.46.0 (2026-12-11)

### Feat

- **macos**: install Rex with the full terminal setup

### Fix

- **install**: link stow packages into the home directory

## v0.45.0 (2026-12-06)

### Feat

- **macos**: enable Touch ID for sudo on demand
- **nvim**: upgrade to AstroNvim v7 and require Neovim 0.12

## v0.44.0 (2026-11-29)

### Feat

- **macos**: show path in Finder title and enforce per-folder sort
- **nvim**: replace dashboard header with fox ascii art
- **personal**: removing arc and adding discord
- **zsh**: track .zprofile with Homebrew shellenv
- **scripts**: add Decision model GPU server setup script
- **macos**: add Finder, Dock and appearance defaults script
- **zsh**: changing the coloration of the git log output and adding author.
- **brew**: adding codeburn.
- **iterm2**: adopting settings for blending etc
- **zsh**: add hunk diff viewer and hd abbreviation

### Fix

- **install**: preserve working completions when generation fails
- **scripts**: modernize docker install and add set -e (#55)
- **macos**: report incomplete Finder sort scans
- **nvim**: update plugins and clean up config for Neovim 0.12
- **brew**: declare scoped trust for third-party taps
- **zsh**: guard platform-specific paths and fall back to builtin cd
- **scripts**: run brew_compare with python3 and resolve repo root
- **yazi**: use url matcher in filetype theme rules
- **yazi**: use url matcher for glow previewer
- **scripts**: harden docker_install.sh
- **install**: expose ~/.local/bin after uv install on macOS
- **install**: init git submodules before stowing
- **install**: clone zsh-abbr with submodules and quote ZSH_CUSTOM
- **install**: install neovim from release tarball on ubuntu
- **install**: add missing arch packages and rename rofi-wayland
- **iterm2**: keep bracketed paste enabled for TUI apps
- quote gl abbreviation to prevent zsh glob error
- **nvim**: handle unnamed ty buffers
- **nvim**: update integrations for AstroNvim 6
- **zsh**: hd shows all changes vs main including staged/unstaged

### Refactor

- **install**: share safe plugin checkout handling
- **scripts**: run brew_compare via uv run --script
- **nvim**: remove AstroNvim template leftovers from user.lua

## v0.43.0 (2026-07-05)

### Feat

- **minimalBrew**: adding herdr as tmux for agents for the minimal installation for macos
- **hypr**: autostart zen browser in workspace 2 (#46)
- **hypr**: add walker launcher support (#47)
- **nvim**: add mayu theme
- **zsh**: source ~/.zshrc.local for per-host overrides
- **zed**: open CLI files in existing window
- **zed**: dock terminal panel to the right
- **zsh**: add PyCharm to PATH

### Fix

- **zsh**: drop ZOXIDE_CMD_OVERRIDE to silence cd warning (#49)
- **zsh**: guard completions.zsh source with -f check (#30)
- **zsh**: guard distro nvm fallback
- **gtk**: use dbus session for theme settings
- **gtk**: handle gsettings failures
- **gtk**: apply dark theme in linux install
- **ghostty**: move macos option as alt to left
- **zsh**: guard Bun PATH setup
- **dotfiles**: address PR review feedback
- **hypr**: update dwindle config for Hyprland 0.55
- **nvim**: replace none-ls with conform, unpin aerial for nvim 0.12+

### Refactor

- **zsh**: remove deprecated uu function

## v0.42.0 (2026-04-30)

### Feat

- **zed**: update panel and agent settings

### Fix

- **zellij**: preserve pane branch title in pi
- **install**: install ekphos via cargo

## v0.41.0 (2026-04-27)

### Feat

- **zed**: adding coding agents to zed

## v0.40.0 (2026-04-24)

### Feat

- **zsh**: show git branch in zellij titles
- **iterm2**: allow clipboard access
- **zellij**: add Alt tab shortcuts
- **install**: add rustup to setup scripts
- **zellij**: add install support and default config

### Fix

- **iterm**: enable focus follows mouse to avoid blocking scrolling in iTerm
- **shell**: correct installer command usage
- **shell**: format scripts for shfmt
- **install**: use paru instead of pacman and yay
- **zsh**: fallback zellij title to root
- **zsh**: optimize zellij title git lookup
- **zsh**: show resolved gwt default target
- **zsh**: default gwt base to main
- **zsh**: remove git-hubflow plugin
- **install**: validate rust toolchain setup
- **zsh**: dedupe path entries
- **install**: avoid rustup shell path changes
- **zsh**: source cargo env after rustup install
- **install**: address zellij review feedback
- **terminal**: improve zellij pane shortcuts on macos
- **ghostty**: improve split divider visibility

### Refactor

- **zsh**: extract zellij title hooks

## v0.39.0 (2026-04-15)

### Feat

- **config**: add ekphos dotfiles and md launcher

### Fix

- **install**: remove opencode stow from mac setup
- **changelog**: keep kitty entries unchanged
- **atuin**: fixing not existing option for atuin import
- **install**: install ekphos on ubuntu
- **install**: install ekphos on macos
- **install**: install ekphos on arch
- **install**: quote zsh path handling
- **zsh**: set default shell in mac install
- **nvim**: fix startup and clarify python setup
- **install**: preserve backups and use ai agent dotfiles
- **zsh**: normalize trailing slash in zoxide cd

## v0.38.0 (2026-04-01)

### Feat

- **config**: add hyprpaper startup and fix update alias
- **install**: import shell history into atuin during setup
- **config**: switch AstroNvim Python tooling to ty and ruff
- **hypr**: add F1 keybinding cheatsheet
- **linux**: add rofi calc launcher
- **hyprlock**: refresh lock screen styling
- **linux**: add hyprland desktop setup
- **brewfile**: add maccy to minimal installation
- **zsh**: add audio abbreviation for pavucontrol
- **zsh**: add git worktree helper functions
- **zshrc**: add tree abbreviation for eza
- **zshrc**: changing shortcuts for git
- **ghostty**: match iTerm color scheme with Cascadia Cove NF font
- **git**: add commitizen configuration templates
- **iterm2**: adding iterm configuration file
- **kitty**: enable copy on select

### Fix

- **atuin**: adding y flag in case for interactive.
- **install**: add error handling for atuin history import
- **iterm2**: apply iTerm2 config for both minimal and full install
- **zoxide**: echo the directory to allow for better visualization of the jump
- **tree**: adding tree for linux

### Refactor

- **linux**: remove legacy albert and i3 configs

## v0.37.0 (2026-02-07)

### Feat

- **installation**: moved always used script to common script

### Refactor

- **agents**: removing the agent stuff and moving to different repository

## v0.36.0 (2026-02-07)

### Feat

- **update**: introducing update and setting uu as deprecated
- **brew**: removing htop, and building a comparing script
- **coderoaster**: adding code roaster agent
- **zsh**: add lt (tree) and lg (git) abbreviations for eza

### Refactor

- **scripts**: consolidate backup_if_exists function into scripts/common.sh
- **chore**: clean CHANGELOG to remove duplicate v0.36.0 entries
- **cz**: fix commitizen tag format from "$version" to "v$version"

## 0.35.0 (2026-01-18)

### Feat

- add pre-commit hooks and configure tooling
- **opencode**: allow todoread command
- **opencode**: add grep and head permissions, document shell tool replacements

## 0.34.0 (2026-01-18)

### Feat

- **git**: auto-push tags with commits

## 0.33.0 (2026-01-18)

### Feat

- **zsh**: add git log abbreviation for last 10 commits
- **ai**: add OpenCode and Claude Code AI tools support

## 0.32.0 (2026-01-14)

### Feat

- **minimalsetup**: Adding a zsh only installation for mac

### Fix

- **Go**: Adding Go home

## 0.31.0 (2026-01-02)

### Feat

- **Shell**: Add pbcopy/pbpaste aliases for Linux
- **Desktop**: Add screenshot script, persistent clipboard, and Dunst config

### Perf

- **zsh**: reduce shell startup time by 58%

## 0.30.1 (2026-01-02)

### Perf

- **Zshrc**: Speeding up zshrc init by 2.8 times

## 0.30.0 (2026-01-02)

### Feat

- **Nvim**: Updating plugins and navigation for nvim

## 0.29.3 (2026-01-02)

### Fix

- **Homedirectory**: Fixing not correct home directories

## 0.29.2 (2026-01-02)

### Fix

- **Ghostty**: Removing ghostty backup file
- **Linux**: Adding correct flags
- **Gitignore**: Adding more files to gitignore

## 0.29.1 (2026-01-02)

### Fix

- **Kubectl**: Removing wrong and duplicate shortcut

## 0.29.0 (2026-01-01)

### Feat

- **Go**: Adding go for the installation on linux
- **Witr**: Adding why is this running tool

### Fix

- **Brewfile**: Adding Tap for Abbreviations

## 0.28.0 (2025-12-19)

### Feat

- **Diff**: Adding shortcut for git diff

## 0.27.1 (2025-12-16)

### Fix

- **Git**: More shortcuts

## 0.27.0 (2025-12-15)

### Feat

- **Nvitop**: Adding nvitop abbr for linux

### Fix

- **Zed**: Adding devstral as default

## 0.26.0 (2025-12-15)

### Feat

- **Nvitop**: Adding nvitop abbr for linux

### Fix

- **Zed**: Adding devstral as default

## 0.25.1 (2025-12-12)

### Fix

- **Cuda**: Adding libraries for deepseek ocr

## 0.25.0 (2025-12-12)

## 0.24.0 (2025-12-12)

### Feat

- **Cuda**: Adding cuda and cuda docker support for the linux setup

## 0.23.1 (2025-12-12)

## 0.23.0 (2025-12-11)

### Feat

- **Linux**: Adding personal applications for linux

## 0.22.2 (2025-12-11)

### Fix

- **Linux**: Removing unnecessary update for freshclam

## 0.22.1 (2025-12-10)

### Fix

- **Zed**: Fixing theme and adding new settings and extensions

## 0.22.0 (2025-12-10)

### Feat

- **Zed**: Adding zed config
- **zed**: adding zed alias

## 0.21.8 (2025-12-10)

## 0.21.7 (2025-12-10)

## 0.21.6 (2025-12-10)

## 0.21.5 (2025-12-10)

### Fix

- **Linux**: Fixing Abbr on linux

## 0.21.4 (2025-12-08)

### Fix

- **Brewfile**: Remove disabled command-x

## 0.21.3 (2025-12-07)

### Fix

- **Readme**: Fix link

## 0.21.2 (2025-11-29)

### Fix

- **NVIM**: User lua config

## 0.21.1 (2025-11-23)

### Fix

- **Commitizen**: Adding Commitizen

## 0.21.0 (2025-12-08)

### Feat

- **Brewfile**: Adding k9s

## 0.20.0 (2025-12-04)

### Feat

- **ZSHRC**: Adding git all shortcut
- **Mac**: Updating installation and zshrc
- **Linux**: Updating Linux install script
- **DockerVM**: Making sure on the vm is always the newest docker version installed
- **Separation**: Separating into personal and work items

## 0.15.0 (2025-12-03)

### Feat

- **Brewfile**: Adding new dependencies for abbreviations
- **MacInstall**: Adding brew executable

## 0.13.0 (2025-11-30)

### Feat

- **ZSH**: Adding coverage report generation and storing as html
- **Zshrc**: Adding shortcut for docker compose build

## 0.11.0 (2025-11-29)

### Feat

- **Zshrc**: Reworking alias to abbreviations

## 0.10.0 (2025-11-23)

### Feat

- **Zshrc**: Ordering and adding folders first for eza

## 0.9.0 (2025-10-29)

### Feat

- Changing the test command to use uv

## 0.8.0 (2025-10-27)

### Feat

- Adding test alias

## 0.7.0 (2025-10-26)

### Feat

- Adding omz update and removing git push for ggp

## 0.6.0 (2025-09-22)

### Feat

- Adding ubuntu server version

## 0.5.0 (2025-09-21)

### Feat

- Adding new shortcut for uv sync

## 0.4.0 (2025-09-07)

### Feat

- Adding Arch Linux config

## 0.2.0 (2024-08-01)

### Feat

- Adding yazi configurations
- Adding kitty and nvim configs

## 0.1.0 (2024-03-31)

### Feat

- Adding brewfile and zshrc setup

## 0.0.0 (2024-02-28)

### Initial

- Initial commit with chezmoi setup
