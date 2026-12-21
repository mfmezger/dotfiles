#!/bin/bash
set -e

# Mayu: nvim/.config/nvim/lua/astrotheme/palettes/mayu.lua
# Use literal RGB values so the installer works before Neovim is installed.
UI_RESET='' UI_GOLD='' UI_GREEN='' UI_CYAN='' UI_BLUE=''
UI_MUTED='' UI_BADGE='' UI_TITLE=''
if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
    UI_RESET=$'\033[0m'
    UI_GOLD=$'\033[38;2;255;196;76m'
    UI_GREEN=$'\033[38;2;158;213;78m'
    UI_CYAN=$'\033[38;2;0;183;201m'
    UI_BLUE=$'\033[38;2;103;150;230m'
    UI_MUTED=$'\033[38;2;136;147;161m'
    UI_BADGE=$'\033[1;38;2;13;14;17;48;2;0;183;201m'
    UI_TITLE=$'\033[1;38;2;184;188;194;48;2;30;35;48m'
fi

ui_banner() {
    local HEIGHT WIDTH RULE
    if [[ -z $UI_RESET ]]; then
        printf 'mfm / dotfiles  ::  macOS  ::  %s\n' "$1"
        return
    fi

    # Non-interactive Bash does not always populate LINES and COLUMNS.
    read -r HEIGHT WIDTH < <(stty size 2> /dev/null) || true
    HEIGHT=${HEIGHT:-${LINES:-24}}
    WIDTH=${WIDTH:-${COLUMNS:-80}}
    if ((WIDTH < 44 || HEIGHT < 12)); then
        printf '%smfm / dotfiles%s  ::  macOS  ::  %s\n' "$UI_CYAN" "$UI_RESET" "$1"
        return
    fi

    printf -v RULE '%*s' "$((WIDTH - 2))" ''
    local TOP=${RULE:23}
    printf '%s╭── %smfm / macOS%s %s %sMAYU%s ──╮%s\n' \
        "$UI_BLUE" "$UI_CYAN" "$UI_BLUE" "${TOP// /─}" "$UI_GOLD" "$UI_BLUE" "$UI_RESET"

    # Scale the 37 x 5 bitmap to the pane, leaving room for the first prompt.
    awk -v w="$((WIDTH - 6))" -v h="$((HEIGHT - 7))" \
        -v cyan="$UI_CYAN" \
        -v blue="$UI_BLUE" -v reset="$UI_RESET" 'BEGIN {
        logo[0] = "###. .##. ##### #### # #... #### .###"
        logo[1] = "#..# #..# ..#.. #... # #... #... #..."
        logo[2] = "#..# #..# ..#.. ###. # #... ###. .##."
        logo[3] = "#..# #..# ..#.. #... # #... #... ...#"
        logo[4] = "###. .##. ..#.. #... # #### #### ###."
        if (h > w / 6) h = int(w / 6)
        for (y = 0; y < h; y++) {
            row = int((y + 0.5) * 5 / h)
            printf "%s│  %s", blue, cyan
            for (x = 0; x < w; x++) {
                col = int((x + 0.5) * length(logo[row]) / w) + 1
                printf "%s", (substr(logo[row], col, 1) == "#" ? "█" : " ")
            }
            printf "%s  │%s\n", blue, reset
        }
    }'
    printf '%s╰%s╯%s\n' "$UI_BLUE" "${RULE// /─}" "$UI_RESET"
    printf '  %s◆%s  %s%s%s\n' "$UI_CYAN" "$UI_RESET" "$UI_MUTED" "$1" "$UI_RESET"
}

UI_WARNINGS=()
UI_STEP=0
UI_SKIPPED=0
UI_WARN_STEPS=0
UI_LAST_WARN=-1

ui_step() {
    UI_STEP=$1
    if [[ -z $UI_RESET ]]; then
        printf '\n[%02d/10] %s\n' "$1" "$2"
        return
    fi
    # Slice ASCII first, even when the shell is running in the C locale.
    local BAR='----------' DONE LEFT
    DONE=${BAR:0:$1}
    LEFT=${BAR:$1}
    printf '\n%s %02d/10 %s%s %s %s  %s%s%s%s\n' \
        "$UI_BADGE" "$1" "$UI_RESET" "$UI_TITLE" "$2" "$UI_RESET" \
        "$UI_GOLD" "${DONE//-/▰}" "${LEFT//-/▱}" "$UI_RESET"
}

ui_info() { printf '  %s↳%s %s\n' "$UI_CYAN" "$UI_RESET" "$1"; }
ui_ok() { printf '  %s✓%s %s\n' "$UI_GREEN" "$UI_RESET" "$1"; }
ui_note() { printf '  %s! %s%s\n' "$UI_GOLD" "$1" "$UI_RESET"; }

ui_skip() {
    UI_SKIPPED=$((UI_SKIPPED + 1))
    ui_info "Skipped: $1"
}

ui_warn() {
    UI_WARNINGS+=("$1")
    if [[ $UI_LAST_WARN != "$UI_STEP" ]]; then
        UI_WARN_STEPS=$((UI_WARN_STEPS + 1))
        UI_LAST_WARN=$UI_STEP
    fi
    ui_note "$1" >&2
}

ui_summary() {
    local MODE="$1" ELAPSED="$2" WARNING LABEL=warnings
    if [[ ${#UI_WARNINGS[@]} -eq 1 ]]; then LABEL=warning; fi
    printf '\n%s MAYU %s%s Installation complete %s\n' "$UI_BADGE" "$UI_RESET" "$UI_TITLE" "$UI_RESET"
    printf '  %s◆ %s%s  ·  %s%02d:%02d%s\n' "$UI_CYAN" "$MODE" "$UI_RESET" \
        "$UI_GOLD" "$((ELAPSED / 60))" "$((ELAPSED % 60))" "$UI_RESET"
    printf '  %s✓ %d OK%s  ·  %s%d skipped%s  ·  %s%d %s%s\n' \
        "$UI_GREEN" "$((UI_STEP - UI_SKIPPED - UI_WARN_STEPS))" "$UI_RESET" \
        "$UI_MUTED" "$UI_SKIPPED" "$UI_RESET" "$UI_GOLD" "${#UI_WARNINGS[@]}" "$LABEL" "$UI_RESET"
    for WARNING in "${UI_WARNINGS[@]}"; do
        ui_note "$WARNING"
    done
}

# Run this file directly to preview the theme without installing anything.
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    ui_banner "$PWD"
    ui_step 1 Homebrew
    ui_ok 'Homebrew already installed'
    ui_step 4 'Rust toolchain'
    ui_skip 'Rust (minimal install)'
    ui_step 9 'macOS settings'
    ui_info 'Configuring Rex: Copy selected text to the clipboard'
    ui_step 10 'Default shell'
    ui_ok 'zsh is already the default shell'
    ui_summary 'Minimal · preview only' 15
fi
