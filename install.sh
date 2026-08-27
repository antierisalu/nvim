#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC="$HOME/.bashrc"
SHELL_CONFIG_DIR="$HOME/.config/shell"

echo "== Installing base packages =="

sudo add-apt-repository ppa:zhangsongcui3371/fastfetch -y

sudo apt update

sudo apt install -y \
  btop \
  build-essential \
  curl \
  eza \
  fd-find \
  fastfetch \
  fzf \
  git \
  ripgrep \
  bat \
  tldr \
  tree \
  unzip \
  xdg-utils \
  zoxide

echo "== Creating configuration directories =="

mkdir -p \
  "$HOME/.config" \
  "$HOME/.local/bin" \
  "$SHELL_CONFIG_DIR"

touch "$BASHRC"

echo "== Fixing Ubuntu command names =="

if command -v fdfind >/dev/null 2>&1; then
  ln -sf "$(command -v fdfind)" \
    "$HOME/.local/bin/fd"
fi

if command -v batcat >/dev/null 2>&1; then
  ln -sf "$(command -v batcat)" \
    "$HOME/.local/bin/bat"
fi

echo "== Configuring PATH =="

if ! grep -qF 'export PATH="$HOME/.local/bin:$PATH"' "$BASHRC"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$BASHRC"
fi

export PATH="$HOME/.local/bin:$PATH"

echo "== Installing Starship =="

if ! command -v starship >/dev/null 2>&1; then
  STARSHIP_INSTALLER="$(mktemp)"
  trap 'rm -f "$STARSHIP_INSTALLER"' EXIT

  curl -fsSL https://starship.rs/install.sh \
    -o "$STARSHIP_INSTALLER"

  sh "$STARSHIP_INSTALLER" --yes

  rm -f "$STARSHIP_INSTALLER"
  trap - EXIT
else
  echo "Starship is already installed"
fi

echo "== Installing latest stable Neovim =="

MACHINE_ARCH="$(uname -m)"

case "$MACHINE_ARCH" in
  x86_64)
    NVIM_ARCHIVE="nvim-linux-x86_64.tar.gz"
    NVIM_DIRECTORY="nvim-linux-x86_64"
    ;;

  aarch64 | arm64)
    NVIM_ARCHIVE="nvim-linux-arm64.tar.gz"
    NVIM_DIRECTORY="nvim-linux-arm64"
    ;;

  *)
    echo "Error: unsupported architecture: $MACHINE_ARCH"
    exit 1
    ;;
esac

NVIM_TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$NVIM_TEMP_DIR"' EXIT

curl -fL \
  "https://github.com/neovim/neovim/releases/download/stable/$NVIM_ARCHIVE" \
  -o "$NVIM_TEMP_DIR/$NVIM_ARCHIVE"

tar -xzf "$NVIM_TEMP_DIR/$NVIM_ARCHIVE" \
  -C "$NVIM_TEMP_DIR"

sudo rm -rf /opt/nvim
sudo mv "$NVIM_TEMP_DIR/$NVIM_DIRECTORY" /opt/nvim
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim

rm -rf "$NVIM_TEMP_DIR"
trap - EXIT

echo "Installed Neovim $(nvim --version | head -n1)"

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
    echo '# Omarchy-style aliases and functions'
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
echo "Then run:"
echo
echo "  nvim"
echo
echo "Wait for the plugins to install."
