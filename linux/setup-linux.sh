#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_step()    { echo -e "${GREEN}==> $1${NC}"; }
print_warning() { echo -e "${YELLOW}Warning: $1${NC}"; }
print_error()   { echo -e "${RED}Error: $1${NC}"; }

if [[ "$(uname)" != "Linux" ]]; then
    print_error "This script is for Linux. Use mac/setup-macos.sh on macOS."
    exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LINUX_DIR="$DOTFILES_DIR/linux"
SHARED_DIR="$DOTFILES_DIR/shared"

# Pacman packages beyond Omarchy defaults
if command -v pacman &>/dev/null; then
    print_step "Installing extra pacman packages..."
    mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$LINUX_DIR/packages.txt")
    if [[ ${#pkgs[@]} -gt 0 ]]; then
        sudo pacman -S --needed --noconfirm "${pkgs[@]}"
    fi
else
    print_warning "pacman not found; skipping package install"
fi

mkdir -p ~/.config ~/.claude ~/.codex ~/.config/herdr ~/.config/opencode

backup_and_link() {
    local src="$1"
    local dest="$2"

    if [[ -e "$dest" && ! -L "$dest" ]]; then
        print_warning "Backing up existing $dest -> $dest.backup"
        mv "$dest" "$dest.backup"
    fi

    if [[ -L "$dest" ]]; then
        rm "$dest"
    fi

    ln -sf "$src" "$dest"
    echo "  Linked $dest -> $src"
}

# Remove only links created by an earlier version of this setup script.
remove_retired_link() {
    local src="$1"
    local dest="$2"

    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        rm "$dest"
        echo "  Removed retired link $dest"
    fi
}

install_tmux_plugin() {
    local repo="$1"
    local revision="$2"
    local dest="$3"

    if [[ -d "$dest/.git" ]]; then
        echo "  tmux plugin already installed: $dest"
        return
    fi

    git clone --quiet "$repo" "$dest"
    git -C "$dest" checkout --quiet "$revision"
    echo "  Installed tmux plugin: $dest"
}

print_step "Wiring bashrc.local into ~/.bashrc..."
# Append-not-symlink: Omarchy migrations sed -i ~/.bashrc, so leave it
# as a plain Omarchy-owned file and just append our source line idempotently.
BASHRC_SOURCE_LINE="[[ -f \"$LINUX_DIR/bashrc.local\" ]] && source \"$LINUX_DIR/bashrc.local\""
LEGACY_BASHRC_SOURCE_LINE='[[ -f ~/dotfiles/linux/bashrc.local ]] && source ~/dotfiles/linux/bashrc.local'
if [[ -f "$HOME/.bashrc" ]] && grep -qF "$LEGACY_BASHRC_SOURCE_LINE" "$HOME/.bashrc"; then
    legacy_line_number="$(grep -nF "$LEGACY_BASHRC_SOURCE_LINE" "$HOME/.bashrc" | head -n 1 | cut -d: -f1)"
    sed -i "${legacy_line_number}c\\$BASHRC_SOURCE_LINE" "$HOME/.bashrc"
    echo "  Updated ~/.bashrc to source this checkout's bashrc.local"
elif [[ -f "$HOME/.bashrc" ]] && ! grep -qF "$BASHRC_SOURCE_LINE" "$HOME/.bashrc"; then
    printf '\n# Personal additions (managed in the dotfiles repo)\n%s\n' \
        "$BASHRC_SOURCE_LINE" >> "$HOME/.bashrc"
    echo "  Appended source line to ~/.bashrc"
else
    echo "  ~/.bashrc already sources bashrc.local (or no ~/.bashrc found)"
fi

print_step "Installing tmux pane navigator..."
mkdir -p "$HOME/.config/tmux/plugins"
install_tmux_plugin \
    "https://github.com/christoomey/vim-tmux-navigator.git" \
    "e41c431a0c7b7388ae7ba341f01a0d217eb3a432" \
    "$HOME/.config/tmux/plugins/vim-tmux-navigator"

print_step "Linking tmux + Neovim pane navigation..."
mkdir -p "$HOME/.config/tmux" "$HOME/.config/nvim/lua/plugins"
backup_and_link \
    "$LINUX_DIR/.config/tmux/tmux.conf.local" \
    "$HOME/.config/tmux/tmux.conf.local"
backup_and_link \
    "$LINUX_DIR/.config/nvim/lua/plugins/tmux-navigator.lua" \
    "$HOME/.config/nvim/lua/plugins/tmux-navigator.lua"

# Keep Omarchy's main tmux config as a plain file so its migrations can edit it.
TMUX_SOURCE_LINE='source-file ~/.config/tmux/tmux.conf.local'
touch "$HOME/.config/tmux/tmux.conf"
if ! grep -qF "$TMUX_SOURCE_LINE" "$HOME/.config/tmux/tmux.conf"; then
    printf '\n# Personal additions (managed in the dotfiles repo)\n%s\n' \
        "$TMUX_SOURCE_LINE" >> "$HOME/.config/tmux/tmux.conf"
    echo "  Updated ~/.config/tmux/tmux.conf"
else
    echo "  ~/.config/tmux/tmux.conf already sources tmux.conf.local"
fi

print_step "Linking shared agent instructions..."
backup_and_link "$SHARED_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
backup_and_link "$SHARED_DIR/AGENTS.md" "$HOME/.codex/AGENTS.md"

print_step "Linking Claude + MCP configs..."
backup_and_link "$LINUX_DIR/.claude/settings.json" "$HOME/.claude/settings.json"
backup_and_link "$LINUX_DIR/.claude/commands"  "$HOME/.claude/commands"
backup_and_link "$LINUX_DIR/.claude/agents"    "$HOME/.claude/agents"
backup_and_link "$LINUX_DIR/.claude/statusline.sh" "$HOME/.claude/statusline.sh"
backup_and_link "$LINUX_DIR/.mcp.json"         "$HOME/.mcp.json"

print_step "Linking OpenCode configs..."
backup_and_link "$LINUX_DIR/.config/opencode/opencode.jsonc" "$HOME/.config/opencode/opencode.jsonc"
backup_and_link "$LINUX_DIR/.config/opencode/tui.json" "$HOME/.config/opencode/tui.json"

print_step "Linking Herdr config..."
backup_and_link "$LINUX_DIR/.config/herdr/config.toml" "$HOME/.config/herdr/config.toml"

print_step "Removing retired personal configs..."
remove_retired_link "$LINUX_DIR/.config/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"
remove_retired_link "$LINUX_DIR/.config/hypr/bindings.conf" "$HOME/.config/hypr/bindings.conf"
remove_retired_link "$LINUX_DIR/.config/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"
remove_retired_link "$LINUX_DIR/.config/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf"
remove_retired_link "$LINUX_DIR/.config/hypr/looknfeel.conf" "$HOME/.config/hypr/looknfeel.conf"
remove_retired_link "$LINUX_DIR/.config/hypr/omambience.conf" "$HOME/.config/hypr/omambience.conf"
remove_retired_link "$LINUX_DIR/.config/waybar/config.jsonc" "$HOME/.config/waybar/config.jsonc"
remove_retired_link "$LINUX_DIR/.config/waybar/style.css" "$HOME/.config/waybar/style.css"
remove_retired_link "$LINUX_DIR/.local/bin/omambience-status" "$HOME/.local/bin/omambience-status"
remove_retired_link "$LINUX_DIR/.local/bin/omambience-stop-all" "$HOME/.local/bin/omambience-stop-all"
remove_retired_link "$LINUX_DIR/.local/bin/omambience-toggle" "$HOME/.local/bin/omambience-toggle"
remove_retired_link "$LINUX_DIR/.local/bin/omambience-volume" "$HOME/.local/bin/omambience-volume"
remove_retired_link "$LINUX_DIR/.local/bin/uair-jump" "$HOME/.local/bin/uair-jump"
remove_retired_link "$LINUX_DIR/.local/bin/uair-notify" "$HOME/.local/bin/uair-notify"
remove_retired_link "$LINUX_DIR/.local/bin/uair-status" "$HOME/.local/bin/uair-status"
remove_retired_link "$LINUX_DIR/.local/bin/uair-stop" "$HOME/.local/bin/uair-stop"
remove_retired_link "$LINUX_DIR/.local/bin/uair-toggle" "$HOME/.local/bin/uair-toggle"

print_step "Linking personal Hyprland overrides..."
mkdir -p "$HOME/.config/hypr"
backup_and_link "$LINUX_DIR/.config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
backup_and_link "$LINUX_DIR/.config/hypr/input.lua" "$HOME/.config/hypr/input.lua"

print_step "Linking personal ~/.local/bin scripts..."
mkdir -p "$HOME/.local/bin"
for script in "$LINUX_DIR"/.local/bin/*; do
    [[ -f "$script" ]] || continue
    backup_and_link "$script" "$HOME/.local/bin/$(basename "$script")"
done

# Trust mise config directory if mise is present
if command -v mise &>/dev/null; then
    print_step "Trusting mise config..."
    mise trust "$DOTFILES_DIR" 2>/dev/null || true
fi

echo ""
print_step "Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Open a new shell or run: source ~/.bashrc"
echo ""
echo "Optional (these will overwrite Omarchy's defaults — opt in deliberately):"
echo "  ln -sfn $LINUX_DIR/.config/nvim     ~/.config/nvim"
echo "  ln -sfn $LINUX_DIR/.config/ghostty  ~/.config/ghostty"
echo "  ln -sf  $LINUX_DIR/.config/starship.toml ~/.config/starship.toml"
