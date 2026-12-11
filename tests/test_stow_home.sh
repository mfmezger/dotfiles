#!/bin/bash
set -e
source "$(dirname "$0")/../scripts/common.sh"

SANDBOX=$(mktemp -d)
trap 'rm -rf "$SANDBOX"' EXIT
export HOME="$SANDBOX/test home"
export DOTFILES_DIR="$HOME/src/dotfiles"
mkdir -p "$DOTFILES_DIR/zsh" "$DOTFILES_DIR/git"
printf 'old config\n' > "$HOME/.zshrc"
printf 'new config\n' > "$DOTFILES_DIR/zsh/.zshrc"
touch "$DOTFILES_DIR/git/.gitconfig"

cd "$DOTFILES_DIR"
backup_if_exists .zshrc
stow_home zsh git
test "$HOME/.zshrc" -ef "$DOTFILES_DIR/zsh/.zshrc"
test "$HOME/.gitconfig" -ef "$DOTFILES_DIR/git/.gitconfig"
grep -Fxq 'old config' "$HOME"/.zshrc.backup.*
test ! -L "$HOME/src/.zshrc"
