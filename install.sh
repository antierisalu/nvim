#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== Installing yay =="

if ! command -v yay >/dev/null 2>&1; then

  YAY_BUILD_DIR="$(mktemp -d)"
  trap 'rm -rf "$YAY_BUILD_DIR"' EXIT

  git clone https://aur.archlinux.org/yay-bin.git "$YAY_BUILD_DIR/yay-bin"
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
  btop \
  fastfetch \
  curl \
  ripgrep \
  fd \
  tree \
  unzip

echo "== Configuring shell =="

mkdir -p "$HOME/.local/bin"

if ! grep -qF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

if ! grep -qF 'n() {' "$HOME/.bashrc"; then
  echo 'n() { if [ "$#" -eq 0 ]; then command nvim .; else command nvim "$@"; fi; }' \
    >> "$HOME/.bashrc"
fi

echo "== Configuring Starship =="

if ! grep -qF 'starship init bash' "$HOME/.bashrc"; then
  echo 'eval "$(starship init bash)"' >> "$HOME/.bashrc"
fi

if [[ -f "$CONFIG_DIR/starship.toml" ]]; then
  cp "$CONFIG_DIR/starship.toml" "$HOME/.config/starship.toml"
fi

echo "== Installing Neovim config =="

mkdir -p "$HOME/.config"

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
echo "Restart your terminal, then run: nvim"
echo "Wait for plugins to install."
