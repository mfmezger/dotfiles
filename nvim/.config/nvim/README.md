# Neovim config

Personal AstroNvim v7 configuration. Requires stable Neovim 0.12 or newer.

## Structure

- `init.lua` - bootstraps `lazy.nvim` and loads the config
- `lua/lazy_setup.lua` - AstroNvim + Lazy setup
- `lua/community.lua` - AstroCommunity imports
- `lua/plugins/` - plugin overrides and custom plugins

## Enabled features

### Core platform

- [AstroNvim v7](https://github.com/AstroNvim/AstroNvim)
- [lazy.nvim](https://github.com/folke/lazy.nvim) for plugin management
- AstroCommunity imports for shared plugin packs

### Language support

Current language/community packs:

- Lua
- Python
  - base pack
  - Ruff integration

### UI and navigation

- `noice.nvim`
- `mini.animate`
- `flash.nvim`
- `harpoon`
- `trouble.nvim`
- `telescope-zoxide`
- `render-markdown.nvim`
- `nvim-spectre`
- `neotest`
- `oil.nvim` on `-`

## Python setup

Python is configured around:

- `ruff` for linting/import organization
- `ty server` as the Python language server
- Default `pyright` and `basedpyright` handlers disabled in favor of the custom `ty` setup

Related files:

- `lua/plugins/astrolsp.lua`
- `lua/plugins/mason.lua`

Installed tools include:

- `lua_ls`
- `ruff`
- `ty`
- `stylua`
- Python DAP support

## Notable customizations

### Editor options

Configured in `lua/plugins/astrocore.lua`:

- relative line numbers enabled
- wrapping enabled
- signcolumn always shown
- diagnostics virtual text enabled
- large buffer protections enabled

### Keymaps

Custom normal-mode mappings include:

- `]b` / `[b` - next/previous buffer
- `<Leader>1` .. `<Leader>9` - jump to buffer by tab position
- `<Leader>bd` - choose a buffer from the tabline and close it
- `-` - open `oil.nvim`

## Plugin notes

Custom plugins and overrides currently live in `lua/plugins/`:

- `user.lua` - `oil.nvim`, `nvim-surround`, custom `snacks.nvim` dashboard header,
  `LuaSnip` filetype extension for JavaScript, `better-escape.nvim` disabled
- `conform.lua` - disables `none-ls` (formatting via `conform.nvim`)
- `mason.lua` - Mason tools installed via `mason-tool-installer`
- `mayu.lua` - custom `astrotheme` palette (`lua/astrotheme/palettes/mayu.lua`)

## Troubleshooting

### Treesitter parsers fail to compile on macOS (`ld: tapi error: malformed file`)

This happens when `xcrun` picks a beta SDK (e.g. `MacOSX27.0.sdk`) that is newer than the
installed Command Line Tools linker. `init.lua` sets `SDKROOT` (inside Neovim only) to the
default `MacOSX.sdk` symlink to avoid this. Then run `:TSUpdate` (or `:TSInstall <lang>`) again.

## Maintenance

### Update plugins

Inside Neovim:

```vim
:Lazy sync
```

### Check tool installs

Inside Neovim:

```vim
:Mason
```

### Lockfile

Plugin versions are pinned in:

- `lazy-lock.json`

## Repo context

This config lives at:

- `nvim/.config/nvim/`

and is intended to be managed via GNU Stow with the rest of this dotfiles repository.
