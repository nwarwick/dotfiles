# Linux setup (Omarchy)

Linux-side complement to the macOS dotfiles. Targets [Omarchy](https://omarchy.org)
(Arch + Hyprland), but the bashrc/setup script work on any Arch-based distro
that has the same Omarchy bash defaults at `~/.local/share/omarchy/`.

All source paths below are relative to the `linux/` directory. The Linux tree
does not depend on files from `mac/`. The one file it takes from outside
`linux/` is `shared/AGENTS.md`, the agent instructions both platforms share.

## What gets wired up

`./setup-linux.sh` does two things:

1. Appends source lines to Omarchy-owned Bash and tmux configs (idempotent),
   so Omarchy can keep migrating those files. See "Why sourced extensions"
   below.
2. **Symlinks** files we own (edits flow through git on either machine):

| Source | Target |
|---|---|
| `linux/bashrc.local` | sourced from `~/.bashrc` (not symlinked) |
| `../shared/AGENTS.md` | `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` |
| `.claude/settings.json` | `~/.claude/settings.json` |
| `.claude/commands` | `~/.claude/commands` |
| `.claude/agents` | `~/.claude/agents` |
| `.claude/statusline.sh` | `~/.claude/statusline.sh` |
| `.mcp.json` | `~/.mcp.json` |
| `.config/herdr/config.toml` | `~/.config/herdr/config.toml` |
| `.config/opencode/opencode.jsonc` | `~/.config/opencode/opencode.jsonc` |
| `.config/opencode/tui.json` | `~/.config/opencode/tui.json` |
| `.config/hypr/bindings.lua` | `~/.config/hypr/bindings.lua` |
| `.config/hypr/input.lua` | `~/.config/hypr/input.lua` |
| `.config/tmux/tmux.conf.local` | `~/.config/tmux/tmux.conf.local` |
| `.config/nvim/lua/plugins/tmux-navigator.lua` | `~/.config/nvim/lua/plugins/tmux-navigator.lua` |

Existing files are backed up to `*.backup` before linking.
Retired repository-managed symlinks are removed without touching local files.

OpenCode's generated dependencies, state, and authentication files remain
machine-local; only its portable plugin configuration is symlinked.

Herdr's logs, sockets, session state, and plugin lock remain machine-local;
only its portable configuration is symlinked.
Its keybindings match the Mac configuration: `Ctrl+Space` is the prefix,
`prefix+Shift+L` selects the previous workspace, and `prefix+backslash`
splits vertically. `Ctrl+H/J/K/L` navigates Neovim splits and Herdr panes
using the personal Neovim navigator spec and the `vim-herdr-navigation`
plugin. Install the Herdr plugin once per machine:

```bash
herdr plugin install paulbkim-dev/vim-herdr-navigation
```

Omarchy owns the main Hyprland entrypoint and defaults. Only personal Lua
override modules are linked. `monitors.lua` is intentionally **not** tracked
because it is per-machine.

The setup also installs a pinned `vim-tmux-navigator` checkout beneath
`~/.config/tmux/plugins/`. Together with the Neovim plugin spec, this enables
seamless `Ctrl+H/J/K/L` navigation between Neovim splits and tmux panes.

### Why sourced extensions

Omarchy ships migrations under `~/.local/share/omarchy/migrations/` that
mutate `~/.bashrc` in place via `sed -i` (e.g., to ensure the interactive
guard line is present). If `~/.bashrc` were a symlink into this repo,
those migrations would silently rewrite the tracked file. We keep
`~/.bashrc` as Omarchy's plain file and append one source line that pulls in
`linux/bashrc.local`. Omarchy also migrates `~/.config/tmux/tmux.conf`, so it
stays plain and sources the tracked `tmux.conf.local` extension.

## What is NOT symlinked (intentional)

Omarchy ships its own opinionated configs for these — replacing them
will lose Omarchy's tuning. The setup script prints opt-in commands at
the end if you want to override:

- `.config/nvim` — Omarchy's LazyVim with `neo-tree`. Only the tmux navigator
  plugin spec is linked individually. The complete dotfiles version adds
  TypeScript / JSON / Ruby / Prettier / ESLint extras and remains opt-in.
- `.config/ghostty` — Omarchy's config wires in theme switching,
  Hyprland fixes, and SSH integration. The dotfiles version is minimal.
- `.config/starship.toml` — Omarchy's prompt is fully styled. The
  dotfiles version only bumps `command_timeout`.

## Shell

`linux/bashrc.local` is sourced *after* Omarchy's defaults, so its
aliases/functions only override when they intentionally redefine a name.
Current additions:

- `ll` — `eza -lah --git --icons=auto` (matches Omarchy's icon styling)
- `bcat` — `bat` (no `cat` alias; Omarchy's stance is to keep `cat`
  as plain `cat` and use `bat` explicitly)
- `lg` — `lazygit`
- `myip` — first non-loopback IPv4
- `gcom` / `gcob` / `gdb` / `gDb` / `gbnuke` — branch helpers,
  default-branch-aware (work in `main`/`master`/`develop` repos via
  `git rev-parse origin/HEAD`)
- `devdir` / `pdevdir` — jump to `~/Documents/2-Areas/dev/{nodal,personal}`
  (no `.nosync` suffix since iCloud isn't in play)

Things deliberately *not* aliased here: `v` (use Omarchy's `n` function,
which does `nvim .` with no args), `c` (Omarchy uses it for `opencode`;
`Ctrl+L` clears the screen anyway), and `EDITOR` (already exported by
`~/.config/uwsm/default`).

Secrets / per-machine overrides go directly in `~/.bashrc` — that file
is no longer symlinked, so private edits stay off git naturally.

## Packages

`linux/packages.txt` lists pacman packages beyond Omarchy's defaults
(currently just `uv` for Python tooling). The Brewfile equivalents
— neovim, fzf, mise, starship, ripgrep, fd, bat, eza, lazygit,
ghostty, JetBrains Mono Nerd Font — are already part of Omarchy.
