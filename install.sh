#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC="$HOME/.bashrc"
SHELL_CONFIG_DIR="$HOME/.config/shell"

echo "== Installing yay =="

if ! command -v yay >/dev/null 2>&1; then
  echo "Installing yay build dependencies..."
  sudo pacman -Syu --needed --noconfirm git base-devel

  YAY_BUILD_DIR="$(mktemp -d)"
  trap 'rm -rf "$YAY_BUILD_DIR"' EXIT

  git clone https://aur.archlinux.org/yay-bin.git \
    "$YAY_BUILD_DIR/yay-bin"

  (
    cd "$YAY_BUILD_DIR/yay-bin"
    makepkg -si --noconfirm
  )
else
  echo "yay is already installed"
fi

echo "== Installing packages with yay =="

yay -Syu --needed --noconfirm \
  neovim \
  starship \
  eza \
  bat \
  fzf \
  zoxide \
  tldr \
  fastfetch \
  btop \
  curl \
  base-devel \
  git \
  ripgrep \
  fd \
  tree \
  unzip \
  ttf-cascadia-code-nerd

echo "== Creating configuration directories =="

mkdir -p \
  "$HOME/.config" \
  "$HOME/.local/bin" \
  "$SHELL_CONFIG_DIR"

touch "$BASHRC"

echo "== Configuring PATH =="

if ! grep -qF 'export PATH="$HOME/.local/bin:$PATH"' "$BASHRC"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$BASHRC"
fi

echo "== Installing shell aliases =="

if [[ -f "$CONFIG_DIR/aliases.sh" ]]; then
  cp "$CONFIG_DIR/aliases.sh" \
    "$SHELL_CONFIG_DIR/aliases.sh"
else
  echo "Error: aliases.sh not found in $CONFIG_DIR"
  exit 1
fi

if ! grep -qF 'source "$HOME/.config/shell/aliases.sh"' "$BASHRC"; then
  {
    echo
    echo '# Omarchy-style aliases and shell functions'
    echo 'source "$HOME/.config/shell/aliases.sh"'
  } >> "$BASHRC"
fi

echo "== Configuring Starship =="

if ! grep -qF 'starship init bash' "$BASHRC"; then
  {
    echo
    echo '# Starship prompt'
    echo 'eval "$(starship init bash)"'
  } >> "$BASHRC"
fi

if [[ -f "$CONFIG_DIR/starship.toml" ]]; then
  cp "$CONFIG_DIR/starship.toml" \
    "$HOME/.config/starship.toml"
else
  echo "Warning: starship.toml not found in $CONFIG_DIR"
fi

echo "== Installing Neovim config =="

if [[ "$CONFIG_DIR" != "$HOME/.config/nvim" ]]; then
  rm -rf "$HOME/.config/nvim"
  cp -a "$CONFIG_DIR" "$HOME/.config/nvim"
else
  echo "Config is already installed at ~/.config/nvim"
fi

echo "== Resetting Neovim state =="

rm -rf "$HOME/.local/share/nvim"
rm -rf "$HOME/.cache/nvim"

echo
echo "=== DONE ==="
echo "Restart your terminal or run:"
echo
echo "  source ~/.bashrc"
echo
echo "Then run: nvim"
echo "Wait for plugins to install."
