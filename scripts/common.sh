#!/bin/bash
set -e

# Plain output for installers without the macOS UI.
if ! declare -F ui_ok > /dev/null; then
    ui_ok() { echo ">>> $1 <<<"; }
    ui_info() { echo ">>> $1 <<<"; }
    ui_warn() { echo "Warning: $1" >&2; }
fi

# ensure_repo TARGET URL [clone options...]. Never update or replace an existing checkout.
ensure_repo() {
    local target="$1" url="$2" origin
    shift 2

    if [[ ! -e "$target" && ! -L "$target" ]]; then
        git clone "$@" -- "$url" "$target"
        return
    fi

    # Require this checkout's own .git (not an enclosing repo), origin and HEAD.
    if [[ -e "$target/.git" ]] && origin=$(git -C "$target" config --local --get remote.origin.url) &&
        [[ "${origin%.git}" == "${url%.git}" ]] && git -C "$target" rev-parse --verify --quiet 'HEAD^{commit}' > /dev/null; then
        ui_ok "Keeping existing checkout: $target"
        return 0
    fi

    printf 'Cannot install %s: %s already exists and is not the expected checkout. Left untouched.\n' "$url" "$target" >&2
    return 1
}

# generate_completion FILENAME COMMAND [ARGS...]. Publish only successful output.
generate_completion() {
    local dir="$HOME/.local/share/zsh/completions" filename="$1" tmp
    shift
    command -v "$1" &> /dev/null || return 0
    if [[ -d "$dir/$filename" ]] || ! mkdir -p "$dir" || ! tmp=$(mktemp "$dir/.${filename}.XXXXXX"); then
        ui_warn "Cannot prepare completion $dir/$filename"
        return 0
    fi
    if ! (
        trap 'rm -f "$tmp"' EXIT
        "$@" > "$tmp" && mv -f "$tmp" "$dir/$filename"
    ); then
        ui_warn "Could not refresh $dir/$filename; leaving it unchanged"
    fi
}

# Shared by all installers, including minimal Ubuntu Server.
generate_base_completions() {
    generate_completion _uv uv generate-shell-completion zsh
    generate_completion _uvx uvx --generate-shell-completion zsh
    generate_completion atuin-init.zsh atuin init zsh
}

generate_container_completions() {
    generate_completion _docker docker completion zsh
    generate_completion _kubectl kubectl completion zsh
    generate_completion _helm helm completion zsh
}

import_atuin_history() {
    command -v atuin &> /dev/null || return 0
    if [[ ${1:-} == --if-empty ]]; then
        local LAST
        if ! LAST=$(atuin history last --format '{time}'); then
            ui_warn "Cannot check Atuin history; skipping import. Retry with 'atuin import auto'."
            return 0
        fi
        if [[ -n $LAST ]]; then
            ui_ok "Atuin history already populated"
            return 0
        fi
    fi
    ui_info "Importing shell history into Atuin"
    atuin import auto || ui_warn "History import failed; retry with 'atuin import auto'."
}

stow_home() {
    stow --dir="$DOTFILES_DIR" --target="$HOME" "$@"
}

backup_if_exists() {
    local target="$HOME/$1"
    local timestamp
    local backup_path
    local counter

    if [ -e "$target" ] && [ ! -L "$target" ]; then
        timestamp="$(date +"%Y%m%d-%H%M%S")"
        backup_path="${target}.backup.${timestamp}"
        counter=1

        while [ -e "$backup_path" ]; do
            backup_path="${target}.backup.${timestamp}.${counter}"
            counter=$((counter + 1))
        done

        ui_info "Backing up existing $target to $backup_path"
        mv "$target" "$backup_path"
    fi
}
