if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Note: we intentionally do NOT set ZOXIDE_CMD_OVERRIDE here.
# The zoxide oh-my-zsh plugin would override `cd` itself, but we define our
# own `cd()` wrapper below (trailing-slash normalization). Letting the plugin
# also claim `cd` triggers zoxide's "redefined after init" warning. By leaving
# the override unset, our wrapper is the sole `cd`, and the warning disappears.

# Echo the matched directory before navigating
export _ZO_ECHO=1

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

if [[ "$OSTYPE" == "linux-gnu"* ]] && [[ -f /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme ]]; then
    ZSH_THEME=""
    POWERLEVEL10K_THEME_PATH="/usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme"
else
    ZSH_THEME="powerlevel10k/powerlevel10k"
    POWERLEVEL10K_THEME_PATH=""
fi

# Base plugins for all systems
plugins=(
    # Git
    git
    gh
    # Docker
    docker
    docker-compose
    pre-commit
    # SSH
    ssh
    # Kubernetes (kubectl/helm are lazy-loaded below for speed)
    golang
    # terminal
    colorize
    colored-man-pages
    eza
    sudo
    history
    rsync
    zoxide
    zsh-autosuggestions
    zsh-syntax-highlighting
)
if [[ -d "$HOME/.ssh" ]]; then
    plugins+=(ssh-agent)
fi
# Platform-specific plugins
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS specific plugins
    plugins+=(brew iterm2 macos)
fi

# OPTIMIZATION: Manually handle completion initialization
# Moved ugly logic to separate file to keep .zshrc clean
if [[ -r "$HOME/dotfiles/zsh/fast_init.zsh" ]]; then
    source "$HOME/dotfiles/zsh/fast_init.zsh"
fi

source $ZSH/oh-my-zsh.sh

if [[ -n "$POWERLEVEL10K_THEME_PATH" ]]; then
    source "$POWERLEVEL10K_THEME_PATH"
fi

# HISTORY SETTINGS
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt HIST_IGNORE_SPACE  # Don't save when prefixed with space
setopt HIST_IGNORE_DUPS   # Don't save duplicate lines
setopt SHARE_HISTORY      # Share history between sessions

# User configuration
# Abbreviations live in one file: zsh-abbr loads it in a single pass, while each
# `abbr --session` call here costs about 13 ms. Must be set before zsh-abbr loads.
if [[ -r "$HOME/dotfiles/zsh-abbr/user-abbreviations" ]]; then
    ABBR_USER_ABBREVIATIONS_FILE="$HOME/dotfiles/zsh-abbr/user-abbreviations"
fi
if [[ "$OSTYPE" == "darwin"* ]]; then
    [[ -r "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-abbr/zsh-abbr.zsh" ]] && source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-abbr/zsh-abbr.zsh"
    [[ -r "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions-abbreviations-strategy/zsh-autosuggestions-abbreviations-strategy.zsh" ]] && source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions-abbreviations-strategy/zsh-autosuggestions-abbreviations-strategy.zsh"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # zsh-abbr: check Arch path first, then oh-my-zsh custom path
    if [[ -f /usr/share/zsh/plugins/zsh-abbr/zsh-abbr.zsh ]]; then
        source /usr/share/zsh/plugins/zsh-abbr/zsh-abbr.zsh
    elif [[ -f ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-abbr/zsh-abbr.zsh ]]; then
        source ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-abbr/zsh-abbr.zsh
    fi
    [[ -r "$HOME/.local/share/zsh-autosuggestions-abbreviations-strategy/zsh-autosuggestions-abbreviations-strategy.zsh" ]] && source "$HOME/.local/share/zsh-autosuggestions-abbreviations-strategy/zsh-autosuggestions-abbreviations-strategy.zsh"
fi
ZSH_AUTOSUGGEST_STRATEGY=( abbreviations $ZSH_AUTOSUGGEST_STRATEGY )
export LANG=en_US.UTF-8

export EDITOR="nvim"

typeset -U path

# Rust toolchain installed via rustup
if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source "$HOME/dotfiles/zsh/zellij_title.zsh"

# Platform-specific update aliases
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS update command
    abbr --quiet --session update="brew update && brew upgrade -y && brew cu -f -a -y && tldr --update && omz update"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Arch Linux update command
    abbr --quiet --session update="paru -Syyu --noconfirm && tldr --update && omz update"
    # Zed editor is called 'zeditor' on Linux
    alias zed="zeditor"
    abbr --quiet --session nvitop="uvx nvitop"
    abbr --quiet --session audio="pavucontrol"

    # CUDA
    if [[ -d /opt/cuda ]]; then
        export PATH="/opt/cuda/bin:$PATH"
        export LD_LIBRARY_PATH="/opt/cuda/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
    # cuSPARSELt
    [[ -d /opt/cusparselt/lib ]] && export LD_LIBRARY_PATH="/opt/cusparselt/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    # Clipboard (macOS style)
    alias pbcopy="xclip -selection clipboard"
    alias pbpaste="xclip -selection clipboard -o"
fi

# Bun
export BUN_INSTALL="$HOME/.bun"
[[ -d "$BUN_INSTALL/bin" ]] && export PATH="$BUN_INSTALL/bin:$PATH"

# Pre-cached completions (moved to separate file for cleaner .zshrc)
if [[ -r "$HOME/dotfiles/zsh/completions.zsh" ]]; then
    source "$HOME/dotfiles/zsh/completions.zsh"
fi

# Normalize trailing slashes for zoxide-backed `cd` queries.
# Without this, `cd project/` falls through to `zoxide query "project/"`,
# which does not match entries stored without the trailing slash.
function cd() {
    (( $+functions[__zoxide_z] )) || { builtin cd "$@"; return }

    if [[ "$#" -eq 1 ]] && [[ "$1" != "/" ]] && [[ ! -d "$1" ]] && [[ "$1" == */ ]]; then
        __zoxide_z "${1%/}"
        return $?
    fi

    __zoxide_z "$@"
}

# YAZI
function yy() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# Git hooks: prefer prek, fall back to pre-commit (same config file and arguments)
function prek() {
    if (( ! $+commands[prek] && $+commands[pre-commit] )); then
        command pre-commit "$@"
    else
        command prek "$@"
    fi
}

# Git Worktree in tmp directory
# Unalias gwt if it exists (conflicts with oh-my-zsh git plugin)
unalias gwt 2>/dev/null

function gwt() {
    local repo_root=$(git rev-parse --show-toplevel 2>/dev/null)
    if [[ -z "$repo_root" ]]; then
        echo "Error: Not a git repository."
        return 1
    fi

    local name="$1"
    local default_target="${GWT_BASE:-main}"
    if [[ -z "$name" ]]; then
        echo "Usage: gwt <name> [target]"
        echo "Default target: $default_target"
        return 1
    fi

    local target="${2:-$default_target}"
    local worktree_dir="/tmp/worktrees/$name"

    # Ensure parent directory exists
    mkdir -p "/tmp/worktrees"

    echo "Creating worktree '$name' for '$target' at '$worktree_dir'..."
    if git worktree add --detach "$worktree_dir" "$target"; then
        if [[ -f "$repo_root/.env" ]]; then
            cp "$repo_root/.env" "$worktree_dir/.env"
            echo "✓ Copied .env"
        fi
        if [[ -f "$repo_root/gcloud.json" ]]; then
            cp "$repo_root/gcloud.json" "$worktree_dir/gcloud.json"
            echo "✓ Copied gcloud.json"
        fi
        cd "$worktree_dir"
    else
        return 1
    fi
}

# Clean up temporary git worktree
function gwtc() {
    local wt_root=$(git rev-parse --show-toplevel 2>/dev/null)
    if [[ -z "$wt_root" ]]; then
        echo "Error: Not in a git repository."
        return 1
    fi

    if [[ -d "$wt_root/.git" ]]; then
        echo "Error: This is the main repository. Use 'git worktree remove' manually if needed."
        return 1
    fi

    local main_repo=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)/..
    echo "Removing worktree at '$wt_root' and returning to main repo..."
    cd "$main_repo" && git worktree remove "$wt_root"
}



# Go
export PATH="$PATH:$HOME/go/bin"

# Antigravity
if [[ -d "$HOME/.antigravity/antigravity/bin" ]]; then
    export PATH="$HOME/dotfiles/scripts:$HOME/.antigravity/antigravity/bin:$PATH"
else
    export PATH="$HOME/dotfiles/scripts:$PATH"
fi

# Node Version Manager
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
if ! command -v nvm >/dev/null 2>&1 && [ -s "/usr/share/nvm/init-nvm.sh" ]; then
    \. "/usr/share/nvm/init-nvm.sh"
fi

[[ -d /Applications/PyCharm.app/Contents/MacOS ]] && export PATH="/Applications/PyCharm.app/Contents/MacOS:$PATH"

# Per-host secrets and overrides (not tracked in dotfiles)
if [[ -f ~/.zshrc.local ]]; then
    source ~/.zshrc.local
fi
