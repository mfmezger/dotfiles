# 🔧 Dotfiles :rocket:

Cross-platform dotfiles for macOS and Linux with modern CLI tools and a development-focused shell setup.

> My recommended extensions for AI engineering can be installed via the VS Code extensions pack: [AI Engineering Extensions Pack](https://marketplace.visualstudio.com/items?itemName=mfmezger.python-ai-engineering).

> **AI Agents**: Claude Code and OpenCode configs are managed in the separate [ai_agent_dotfiles](https://github.com/mfmezger/ai_agent_dotfiles) repository.

## Quick Install

```bash
git clone --recurse-submodules https://github.com/mfmezger/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### macOS

The installer is interactive — it prompts for minimal vs. full install and personal packages:

```bash
./install_mac.sh
```

**Optional: Touch ID for sudo** (macOS Sonoma or newer, with a fingerprint enrolled). From the repository root, run:

```bash
./scripts/enable_sudo_touch_id.sh
sudo -k && sudo -v  # Clear cached credentials and test the prompt
```

Your password still works. The command creates `/etc/pam.d/sudo_local` without replacing existing settings. To undo, remove the `auth sufficient pam_tid.so` line with `sudoedit /etc/pam.d/sudo_local`.

**Brewfile profiles:**

| Profile | File | When to use |
| --- | --- | --- |
| Full | `Brewfile` | Work machine with DevOps/cloud tools |
| Minimal | `Brewfile.minimal` | Shell essentials only (zsh, git, eza, yazi, zellij) |
| Personal | `Brewfile.personal` | AI coding agents, messaging, media (add on top) |

### Arch Linux / CachyOS

```bash
./install_linux.sh
```

### Ubuntu (Minimal Setup)

```bash
./install_ubuntu_server.sh
```

### Neovim shortcuts missing after a dotfiles update

If Neovim starts but shortcuts such as `]b` stop working, check `:messages`
for an AstroCore setup error. On Neovim 0.13, an older AstroNvim checkout can
fail while setting `diffopt`, before registering the mappings. Pulling the
tracked `lazy-lock.json` does not update already installed plugins.

With the `nvim` config stowed, close Neovim and restore the pinned versions:

```bash
nvim --headless '+Lazy! restore' +qa
```

Reopen Neovim with two files and press `]b` to verify it switches buffers.

## Change Git Name and Email

Create a `~/.gitconfig.local` file to set your user details without modifying the tracked config:

```bash
cat <<EOF > ~/.gitconfig.local
[user]
    name = Your Name
    email = your.email@example.com
EOF
```

## Per-Host Zsh Overrides

`zsh/.zshrc` sources `~/.zshrc.local` at the end if it exists, so you can keep
machine-specific settings and secrets out of the tracked dotfiles:

```bash
cat <<'EOF' > ~/.zshrc.local
# Secrets / API keys
export OPENAI_API_KEY="sk-..."

# Host-specific PATH additions
export PATH="$HOME/.local/bin:$PATH"

# Work-only aliases or proxy settings
alias vpn="sudo openconnect vpn.example.com"
export HTTPS_PROXY="http://proxy.corp:3128"
EOF
```

Typical uses: API keys, proxy/VPN settings, work-vs-personal aliases, and any
`PATH` tweaks that only apply to one machine. The file overrides anything set
earlier in `.zshrc` because it is sourced last.

## What's Included

- **Shell**: Zsh + Oh My Zsh + Powerlevel10k
- **Terminal**: Ghostty
- **Terminal Multiplexer**: Zellij
- **Editors**: Neovim, Zed
- **File Navigation**: eza, yazi, zoxide, fd
- **Text & Viewers**: bat, glow, chroma, jq
- **System Monitoring**: btop, htop, dust, duf, fastfetch
- **Git**: git-delta, gh, onefetch, commitizen
- **History & Docs**: atuin, tealdeer
- **DevOps**: k9s, kubectl, helm
- **Launcher**: Walker (Linux), Raycast (macOS)

## Repository Structure

```bash
~/dotfiles/
├── .github/                 # GitHub Actions workflows
├── zsh/                     # Zsh configuration (.zshrc, .zprofile, .p10k.zsh)
├── nvim/                    # Neovim configuration
├── ghostty/                 # Ghostty terminal config
├── zellij/                  # Zellij configuration
├── ekphos/                  # Ekphos notes app config
├── git/                     # Git configuration (.gitconfig)
├── yazi/                    # Yazi file manager
├── zed/                     # Zed editor config
├── iterm2/                  # iTerm2 configuration (macOS)
├── hypr/                    # Hyprland configuration (Linux)
├── waybar/                  # Waybar configuration (Linux)
├── rofi/                    # Rofi launcher config/fallback (Linux)
├── walker/                  # Walker launcher config (Linux)
├── gtk/                     # GTK theming/config (Linux)
├── scripts/                 # Utility scripts
├── Brewfile                 # macOS packages
├── Brewfile.personal        # macOS personal packages
├── Brewfile.minimal         # Minimal macOS package set
├── install_mac.sh           # macOS installer
├── install_linux.sh         # Arch Linux installer
└── install_ubuntu_server.sh # Ubuntu terminal setup
```

## Reference Docs

- [docs/shortcuts.md](docs/shortcuts.md) — shell abbreviations, aliases, and Zellij shortcuts
- [docs/stow.md](docs/stow.md) — GNU Stow usage, package mapping, and conflict handling
- [docs/decision_gpu_server.md](docs/decision_gpu_server.md) — Decision model (System One API) on a GPU VM

## Stow Quick Start

This repo uses [GNU Stow](https://www.gnu.org/software/stow/) to symlink configs into your home directory.

```bash
cd ~/dotfiles

# macOS
stow zsh git nvim ghostty zellij ekphos yazi zed

# Arch Linux / CachyOS
stow zsh nvim yazi zellij git ghostty ekphos zed dunst hypr waybar rofi walker gtk

# Ubuntu (minimal)
stow zsh git nvim zellij ekphos
```

For dry runs, unstow/restow commands, package details, and conflict troubleshooting, see [docs/stow.md](docs/stow.md).

## Related Repositories

After installing the main dotfiles, set up AI agent configs from the separate repository if you use them:

```bash
git clone https://github.com/mfmezger/ai_agent_dotfiles.git ~/ai_agent_dotfiles
cd ~/ai_agent_dotfiles
./install.sh
```
