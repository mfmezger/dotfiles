#!/bin/bash
set -e # Exit immediately if a command exits with a non-zero status

# Get the directory of this script
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$DOTFILES_DIR/scripts/installer_ui.sh"
ui_banner "$DOTFILES_DIR"

source "$DOTFILES_DIR/scripts/common.sh"

ui_step 1 "Homebrew"
if ! command -v brew &> /dev/null; then
    ui_info "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for this session
    if [ -x "/opt/homebrew/bin/brew" ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x "/usr/local/bin/brew" ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
else
    ui_ok "Homebrew already installed"
fi

# Keep native Homebrew output in logs, plain terminals and on hosts without Python.
install_bundle() {
    if [[ -n $UI_RESET && -x /usr/bin/python3 ]] && /usr/bin/python3 -I -c 'import pty' 2> /dev/null; then
        /usr/bin/python3 -I "$DOTFILES_DIR/scripts/brew_dashboard.py" --file="$1"
    else
        brew bundle --verbose --file="$1"
    fi
}

ui_step 2 "Brew packages"
read -p "${UI_GOLD}? ${UI_RESET}Do you want a minimal install (zsh essentials + zellij)? ${UI_CYAN}(y/N)${UI_RESET} " -n 1 -r
echo # move to a new line
MINIMAL_INSTALL=$REPLY
if [[ $MINIMAL_INSTALL =~ ^[Yy]$ ]]; then
    ui_info "Installing minimal brew packages (zsh essentials + zellij)"
    install_bundle "$DOTFILES_DIR/Brewfile.minimal"
else
    ui_info "Installing full brew packages"
    install_bundle "$DOTFILES_DIR/Brewfile"

    # 2.1 Install Personal Packages (Optional - only for full install)
    read -p "${UI_GOLD}? ${UI_RESET}Do you want to install personal packages (Obsidian, WhatsApp, VLC, etc.)? ${UI_CYAN}(y/N)${UI_RESET} " -n 1 -r
    echo # (optional) move to a new line
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ui_info "Installing Personal Brew packages"
        install_bundle "$DOTFILES_DIR/Brewfile.personal"
    else
        ui_note "Skipping personal packages"
    fi
fi

ui_step 3 "Python tools · uv"
ui_info "Installing uv"
if ! command -v uv &> /dev/null; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
else
    ui_ok "uv already installed"
fi

# Ensure uv is in PATH for this session
export PATH="$HOME/.local/bin:$PATH"

ui_step 4 "Rust toolchain"
if [[ ! $MINIMAL_INSTALL =~ ^[Yy]$ ]]; then
    ui_info "Installing rustup"
    if ! command -v rustup &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
    else
        ui_ok "rustup already installed"
    fi

    if [ -f "$HOME/.cargo/env" ]; then
        . "$HOME/.cargo/env"
    fi

    if ! cargo --version &> /dev/null; then
        ui_info "Configuring default Rust toolchain (stable)"
        rustup default stable
    else
        ui_ok "Rust toolchain already configured"
    fi
else
    ui_note "Skipping rustup for minimal install"
fi

ui_step 5 "Oh My Zsh"
ui_info "Installing Oh My Zsh"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    ui_ok "Oh My Zsh already installed"
fi

ui_step 6 "Plugins & themes"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

ensure_repo "$ZSH_CUSTOM/themes/powerlevel10k" https://github.com/romkatv/powerlevel10k.git --depth=1
ensure_repo "$ZSH_CUSTOM/plugins/zsh-autosuggestions" https://github.com/zsh-users/zsh-autosuggestions
ensure_repo "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" https://github.com/zsh-users/zsh-syntax-highlighting.git

ui_step 7 "Shell completions"
ui_info "Generating shell completions"
generate_base_completions
import_atuin_history
generate_completion _gh gh completion -s zsh
if [[ ! $MINIMAL_INSTALL =~ ^[Yy]$ ]]; then
    generate_container_completions
fi

ui_step 8 "Dotfiles"
ui_info "Updating git submodules"
git -C "$DOTFILES_DIR" submodule update --init --recursive

ui_info "Linking dotfiles"
cd "$DOTFILES_DIR"

# Backup common conflict files
backup_if_exists ".zshrc"
backup_if_exists ".zprofile"
backup_if_exists ".p10k.zsh"

# Run stow based on installation type
if [[ $MINIMAL_INSTALL =~ ^[Yy]$ ]]; then
    # Minimal install: link zsh essentials and zellij
    backup_if_exists ".config/zellij"
    stow_home zsh zellij
    echo ""
    ui_ok "Minimal dotfiles linked"
    echo ""
    echo "What was installed:"
    echo "  - Zsh with Oh My Zsh + Powerlevel10k theme"
    echo "  - Zellij terminal multiplexer with dotfile config"
    echo "  - Essential plugins: zsh-autosuggestions, zsh-syntax-highlighting, zsh-abbr"
    echo "  - Core tools: atuin, zoxide, eza, bat, yazi, stow"
    echo "  - Development: go, gh, git-delta, uv, fastfetch"
    echo "  - Rust toolchain via rustup was skipped"
    echo "  - Nerd Font for Powerlevel10k icons"
    echo ""
    echo "What was NOT installed:"
    echo "  - GUI applications (terminals, browsers, editors)"
    echo "  - Docker/Kubernetes tools"
    echo "  - System monitoring tools"
    echo "  - Neovim, Yazi, Git, Ghostty, Zed configs (not stowed)"
    echo ""
else
    # Full install: link all dotfiles
    backup_if_exists ".gitconfig"
    backup_if_exists ".config/nvim"
    backup_if_exists ".config/yazi"
    backup_if_exists ".config/zellij"
    backup_if_exists ".config/ghostty"
    backup_if_exists ".config/ekphos"
    mkdir -p "$HOME/Documents/ekphos"
    backup_if_exists ".config/zed"

    stow_home zsh nvim yazi zellij git ghostty ekphos zed

    echo ""
    ui_ok "Full dotfiles linked"
    echo ""
    echo "What was also installed:"
    echo "  - Rust toolchain via rustup"
    echo ""
fi

ui_step 9 "macOS settings"
if [[ "$OSTYPE" == "darwin"* ]]; then
    ui_info "Configuring iTerm2: Load preferences from dotfiles"
    defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES_DIR/iterm2"
    defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

    # Keep bracketed paste enabled. iTerm2 offers to disable it on host change
    # ("paste bracketing was left on") and answering "Always" sets this key.
    # With bracketing off, TUI apps (pi, claude, vim) receive multi-line pastes
    # as raw newlines, so every line is submitted as a separate input.
    # NoSync* keys never sync to PrefsCustomFolder, so it must be set here.
    ui_info "Configuring iTerm2: Keep bracketed paste enabled"
    defaults write com.googlecode.iterm2 NoSyncTurnOffBracketedPasteOnHostChange -bool false

    ui_info "Configuring Rex: Copy selected text to the clipboard"
    defaults write com.superlogical.rex Workspace.terminalCopyOnSelect -bool true

    # Finder, Dock, screenshots, appearance
    "$DOTFILES_DIR/scripts/macos_defaults.sh"
fi

ui_step 10 "Default shell"
ui_info "Setting zsh as default shell"
ZSH_PATH="$(command -v zsh)"
if [ "$SHELL" != "$ZSH_PATH" ]; then
    if grep -qFx "$ZSH_PATH" /etc/shells; then
        chsh -s "$ZSH_PATH"
    else
        ui_note "Warning: $ZSH_PATH is not listed in /etc/shells, so the default shell was not changed."
        ui_note "To set it manually, run:"
        echo "sudo sh -c 'echo \"$ZSH_PATH\" >> /etc/shells'"
        echo "chsh -s \"$ZSH_PATH\""
    fi
else
    ui_ok "zsh is already the default shell"
fi

ui_ok "Installation complete!"
echo
ui_note "Don't forget to set your git name and email!"
echo "Create ~/.gitconfig.local:"
echo ""
echo 'cat <<EOF > ~/.gitconfig.local'
echo '[user]'
echo '    name = Your Name'
echo '    email = your.email@example.com'
echo 'EOF'

echo ""
ui_note "Please log out and log back in for any shell changes to take effect."
