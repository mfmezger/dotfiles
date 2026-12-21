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

ui_step() {
    if [[ -z $UI_RESET ]]; then
        printf '\n[%02d/10] %s\n' "$1" "$2"
        return
    fi
    # Slice ASCII first, even when the shell is running in the C locale.
    local BAR='----------' DONE LEFT
    DONE=${BAR:0:$1}
    LEFT=${BAR:$1}
    printf '\n%s %02d/10 %s%s %s %s  %s%s%s%s%s\n' \
        "$UI_BADGE" "$1" "$UI_RESET" "$UI_TITLE" "$2" "$UI_RESET" \
        "$UI_CYAN" "${DONE//-/▰}" "$UI_MUTED" "${LEFT//-/▱}" "$UI_RESET"
}

ui_info() { printf '  %s↳%s %s\n' "$UI_CYAN" "$UI_RESET" "$1"; }
ui_ok() { printf '  %s✓%s %s\n' "$UI_GREEN" "$UI_RESET" "$1"; }
ui_note() { printf '  %s! %s%s\n' "$UI_GOLD" "$1" "$UI_RESET"; }

# Run this file directly to preview the theme without installing anything.
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    ui_banner "$PWD"
    ui_step 1 Homebrew
    ui_ok 'Homebrew already installed'
    ui_step 4 'Rust toolchain'
    ui_note 'Skipping rustup for minimal install'
    ui_step 9 'macOS settings'
    ui_info 'Configuring Rex: Copy selected text to the clipboard'
    ui_step 10 'Default shell'
    ui_ok 'Preview complete — nothing was installed.'
fi
