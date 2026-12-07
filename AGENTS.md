# AGENTS.md

This file provides guidance to Codex when working in this repository.

## Repository overview

Personal dotfiles with fully isolated macOS and Omarchy / Arch Linux trees.
Do not introduce dependencies between `mac/` and `linux/`; a platform setup
must continue to work using only files beneath its own directory and `shared/`.

## Setup

```bash
./mac/setup-macos.sh     # macOS: Homebrew, packages, symlinks, tmux plugins
./linux/setup-linux.sh   # Omarchy/Arch: pacman extras + safe symlinks/copies
```

## Git workflow

Commit directly to `main`. This is a single-owner repository, so do not create
feature branches or open pull requests unless asked.

## Structure

| Path | Purpose |
|---|---|
| `mac/` | Plain Zsh, tmux, Git, mise, LazyVim, OpenCode, and Homebrew baseline |
| `linux/` | Preserved Omarchy shell, personal Lua overrides, agent, and optional app configs |
| `shared/AGENTS.md` | Global agent instructions for both platforms, linked to `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`. Not guidance for this repository; that is this file |
| `mac/setup-macos.sh` | macOS installer |
| `linux/setup-linux.sh` | Linux installer |

## macOS notes

- The shell uses native Zsh completion and `vcs_info`; do not add Oh My Zsh or
  Starship without an explicit request.
- `mac/.zshrc`, `mac/.tmux.conf`, and `mac/.config/nvim/` reflect the baseline
  Mac's active configuration.
- Ghostty currently uses its defaults and AeroSpace is not part of the macOS
  baseline.
- Machine-local Git identity and credentials stay in `~/.gitconfig.local`.

## Neovim configuration

Both platforms have independent LazyVim trees. Custom plugin specs belong in
the relevant platform's `.config/nvim/lua/plugins/` directory. Follow LazyVim
plugin-spec conventions and do not copy a change across platforms implicitly.

## Linux / Omarchy notes

- `linux/setup-linux.sh` appends an idempotent source line for
  `linux/bashrc.local` to `~/.bashrc`.
- `~/.bashrc` is intentionally not symlinked because Omarchy migrations edit it
  in place.
- Omarchy owns the Hyprland entrypoint, defaults, themes, and shell. Only
  personal Lua overrides are symlinked; monitor settings remain machine-local.
- Omarchy's Neovim, Ghostty, and Starship configs are preserved by default;
  Linux-owned alternatives are opt-in.
