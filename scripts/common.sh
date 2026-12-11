#!/bin/bash
set -e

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
        echo ">>> Keeping existing checkout: $target <<<"
        return 0
    fi

    printf 'Cannot install %s: %s already exists and is not the expected checkout. Left untouched.\n' "$url" "$target" >&2
    return 1
}

# generate_completion FILENAME COMMAND [ARGS...]. Publish only successful output.
generate_completion() (
    local dir="$HOME/.local/share/zsh/completions" filename="$1" tmp
    shift
    command -v "$1" &> /dev/null || return 0
    if [[ -d "$dir/$filename" ]] || ! mkdir -p "$dir" || ! tmp=$(mktemp "$dir/.${filename}.XXXXXX"); then
        echo "Warning: cannot prepare completion $dir/$filename" >&2
        return 0
    fi
    trap 'rm -f "$tmp"' EXIT
    if ! "$@" > "$tmp" || ! mv -f "$tmp" "$dir/$filename"; then
        echo "Warning: could not refresh $dir/$filename; leaving it unchanged" >&2
    fi
)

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
    echo ">>> Importing shell history into atuin <<<"
    atuin import auto || echo "Warning: history import failed; retry with 'atuin import auto'." >&2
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

        echo "Backing up existing $target to $backup_path"
        mv "$target" "$backup_path"
    fi
}
