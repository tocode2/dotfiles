#!/bin/bash

set -e

DOTFILES="$HOME/dotfiles"

echo "=== Installing Dotfiles (copy mode) ==="

if [ ! -d "$DOTFILES" ]; then
  echo "Error: $DOTFILES does not exist."
  exit 1
fi

backup_existing() {
  local target="$1"
  if [ -L "$target" ]; then
    rm -f "$target"
  elif [ -e "$target" ]; then
    rm -rf "$target.backup"
    mv "$target" "$target.backup"
  fi
}

# ----------------------------------------
# Neovim / LazyVim
# ----------------------------------------

if [ -d "$DOTFILES/nvim" ]; then
  echo "[Neovim/LazyVim] Installing..."
  mkdir -p "$HOME/.config"
  backup_existing "$HOME/.config/nvim"
  cp -R "$DOTFILES/nvim" "$HOME/.config/nvim"
else
  echo "[Neovim/LazyVim] Skipped (no backup found)."
fi

# ----------------------------------------
# Ghostty
# ----------------------------------------

if [ -d "$DOTFILES/ghostty" ]; then
  echo "[Ghostty] Installing..."
  GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
  backup_existing "$GHOSTTY_DIR"
  mkdir -p "$GHOSTTY_DIR"
  cp -R "$DOTFILES/ghostty/"* "$GHOSTTY_DIR/"
else
  echo "[Ghostty] Skipped (no backup found)."
fi

# ----------------------------------------
# AeroSpace
# ----------------------------------------

if [ -f "$DOTFILES/aerospace/aerospace.toml" ]; then
  echo "[AeroSpace] Installing..."
  backup_existing "$HOME/.aerospace.toml"
  cp "$DOTFILES/aerospace/aerospace.toml" "$HOME/.aerospace.toml"
else
  echo "[AeroSpace] Skipped (no backup found)."
fi

# ----------------------------------------
# zsh (~/.zshrc)
# ----------------------------------------

ZSH_SRC="$DOTFILES/zsh/zshrc"
ZSHRC="$HOME/.zshrc"

if [ -f "$ZSH_SRC" ]; then
  echo "[zsh] Installing .zshrc..."
  backup_existing "$ZSHRC"
  cp "$ZSH_SRC" "$ZSHRC"
else
  echo "[zsh] No backed-up .zshrc found, keeping current one."
  touch "$ZSHRC"
fi

# ----------------------------------------
# zsh plugins (brew: zsh-autosuggestions, zsh-syntax-highlighting)
# ----------------------------------------

BREW_PREFIX="$(brew --prefix)"

AUTOSUGG="$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
SYNTAX="$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

add_line() {
  local line="$1"
  if ! grep -qF "$line" "$ZSHRC" 2>/dev/null; then
    echo "$line" >> "$ZSHRC"
  fi
}

echo "[zsh] Setting up plugins..."

if [ -f "$AUTOSUGG" ]; then
  add_line 'source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh'
else
  echo "[zsh] Warning: zsh-autosuggestions not found. Run: brew install zsh-autosuggestions"
fi

# NOTE: zsh-syntax-highlighting must be sourced at the END of .zshrc.
if [ -f "$SYNTAX" ]; then
  add_line 'source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh'
else
  echo "[zsh] Warning: zsh-syntax-highlighting not found. Run: brew install zsh-syntax-highlighting"
fi

echo ""
echo "=== Installation Complete ==="
echo "설정 적용을 위해 실행 중인 앱은 재시작하세요."
echo "터미널을 새로 열거나 'exec zsh'를 실행하세요."
