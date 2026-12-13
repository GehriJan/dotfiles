#!/usr/bin/env bash
#
# install.sh — Symlink dotfiles from this repository into $HOME.
#
# Usage:
#   ./install.sh            # Link all dotfiles (backs up existing non-symlink files)
#   ./install.sh --dry-run  # Preview what would be linked without making changes
#   ./install.sh --help     # Show this help message
#

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
DRY_RUN=false
BACKED_UP=false

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

info()  { printf "${BLUE}[INFO]${NC}  %s\n" "$1"; }
ok()    { printf "${GREEN}[LINK]${NC}  %s\n" "$1"; }
warn()  { printf "${YELLOW}[WARN]${NC}  %s\n" "$1"; }
error() { printf "${RED}[ERR]${NC}   %s\n" "$1" >&2; }

usage() {
  sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
  case "$arg" in
    --dry-run|-n)
      DRY_RUN=true
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      error "Unknown option: $arg"
      usage
      exit 1
      ;;
  esac
done

# Detect OS
OS="$(uname -s)"
case "$OS" in
  Darwin)
    VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
    LAZYGIT_CONFIG_DIR="$HOME/Library/Application Support/lazygit"
    ;;
  Linux)
    VSCODE_USER_DIR="$HOME/.config/Code/User"
    LAZYGIT_CONFIG_DIR="$HOME/.config/lazygit"
    ;;
  *)
    warn "Unrecognized OS '$OS'; defaulting to XDG paths."
    VSCODE_USER_DIR="$HOME/.config/Code/User"
    LAZYGIT_CONFIG_DIR="$HOME/.config/lazygit"
    ;;
esac

# Create a symlink from $src (in repo) to $dest (on system).
# If $dest exists and is not already a symlink, back it up first.
link_file() {
  local src="$1"
  local dest="$2"

  if [ ! -e "$src" ]; then
    warn "Source does not exist, skipping: $src"
    return
  fi

  local dest_dir
  dest_dir="$(dirname "$dest")"

  if $DRY_RUN; then
    if [ -L "$dest" ]; then
      info "[dry-run] Would relink: $dest -> $src"
    elif [ -e "$dest" ]; then
      info "[dry-run] Would back up $dest to $BACKUP_DIR and link -> $src"
    else
      info "[dry-run] Would link: $dest -> $src"
    fi
    return
  fi

  mkdir -p "$dest_dir"

  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    BACKED_UP=true
    warn "Backed up existing $dest to $BACKUP_DIR/"
  fi

  ln -sfn "$src" "$dest"
  ok "$dest -> $src"
}

info "Dotfiles directory: $DOTFILES_DIR"
info "Detected OS: $OS"
$DRY_RUN && info "Running in dry-run mode (no changes will be made)."

# Shell
link_file "$DOTFILES_DIR/zsh/.zshrc"               "$HOME/.zshrc"
link_file "$DOTFILES_DIR/zsh/.zsh_aliases"         "$HOME/.zsh_aliases"
[ -f "$DOTFILES_DIR/bash/.bashrc" ] && link_file "$DOTFILES_DIR/bash/.bashrc" "$HOME/.bashrc"

# Editors & Terminal
link_file "$DOTFILES_DIR/vim/.vimrc"               "$HOME/.vimrc"
link_file "$DOTFILES_DIR/nvim"                     "$HOME/.config/nvim"
link_file "$DOTFILES_DIR/tmux/.tmux.conf"          "$HOME/.tmux.conf"
link_file "$DOTFILES_DIR/lazygit/config.yml"       "$LAZYGIT_CONFIG_DIR/config.yml"

# VS Code
link_file "$DOTFILES_DIR/vscode/settings.json"     "$VSCODE_USER_DIR/settings.json"
link_file "$DOTFILES_DIR/vscode/keybindings.json"  "$VSCODE_USER_DIR/keybindings.json"

if $BACKED_UP; then
  info "Previous files were backed up to: $BACKUP_DIR"
fi

info "Done! Restart your shell or run 'source ~/.zshrc' to apply changes."
