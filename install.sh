#!/usr/bin/env bash
set -e

echo "== Installing base packages =="

sudo add-apt-repository ppa:zhangsongcui3371/fastfetch -y

sudo apt update
sudo apt install -y \
  btop fastfetch curl build-essential \
  ripgrep fd-find tree unzip

echo "== Fixing fd =="

mkdir -p ~/.local/bin
ln -sf "$(which fdfind)" ~/.local/bin/fd

if ! grep -q '.local/bin' ~/.bashrc; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
fi

echo "== Adding nvim shortcut =="

if ! grep -q 'n()' ~/.bashrc; then
  echo 'n() { if [ "$#" -eq 0 ]; then command nvim .; else command nvim "$@"; fi; }' >> ~/.bashrc
fi

source ~/.bashrc

echo "== Installing Neovim =="

curl -L -o nvim.tar.gz \
https://github.com/neovim/neovim/releases/download/stable/nvim-linux-x86_64.tar.gz

tar xzf nvim.tar.gz
sudo rm -rf /opt/nvim
sudo mv nvim-linux-x86_64 /opt/nvim
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
rm nvim.tar.gz

echo "== Installing your config =="

mkdir -p ~/.config
rm -rf ~/.config/nvim
cp -r "$(pwd)" ~/.config/nvim

echo "== Resetting Neovim state =="

rm -rf ~/.local/share/nvim
rm -rf ~/.cache/nvim

echo ""
echo "=== DONE ==="
echo "Run: nvim"
echo "Wait for plugins to install."
