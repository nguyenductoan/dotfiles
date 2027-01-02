#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Works wherever this repo is cloned; re-run after moving it.
set -euo pipefail

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)

# link <repo-relative src> <dest>: back up a real file/dir at dest, then symlink.
# -n: replace an existing symlink-to-dir instead of creating a link inside it.
link() {
  local src="$DOTFILES/$1" dest=$2
  [ -e "$src" ] || { echo "  skip $1 (missing)"; return 0; }
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)"
    echo "  backed up existing $dest"
  fi
  ln -sfn "$src" "$dest"
  echo "  $dest -> $src"
}

# Installers and IT tools edit the home files directly. Keep them local and
# relink only the shared configs when this checkout moves.
install_local_config() {
  local src=$1 dest=$2 tmp
  link "$src" "$dest.shared"

  # Migrate the old direct symlink, but preserve any existing local config.
  if [[ -L "$dest" && "$dest" -ef "$DOTFILES/$src" ]]; then
    echo "  migrating $dest"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    echo "  keeping $dest"
    if ! grep -Fq "${dest##*/}.shared" "$dest"; then
      echo "  To load the shared settings, add the following to $dest:"
      cat
    fi
    return 0
  fi

  tmp=$(mktemp "$dest.XXXXXX")
  cat > "$tmp"
  mv "$tmp" "$dest"
  echo "  created local $dest"
}

echo "Symlinking dotfiles from $DOTFILES"

echo "git"
install_local_config git/.gitconfig ~/.gitconfig <<'EOF'
[include]
    path = ~/.gitconfig.shared
EOF
link git/.gitignore_global ~/.gitignore_global

echo "inputrc"
link config/.inputrc ~/.inputrc

echo "neovim"
link config/nvim/init.lua          ~/.config/nvim/init.lua
link config/nvim/lua               ~/.config/nvim/lua
link config/nvim/colors            ~/.config/nvim/colors
link config/nvim/coc-settings.json ~/.config/nvim/coc-settings.json

echo "ghostty"
# ~/.config/ghostty works on macOS and Linux. On macOS Ghostty also reads
# ~/Library/Application Support/com.mitchellh.ghostty/config(.ghostty) afterwards,
# so anything set there overrides this file.
link config/ghostty/config ~/.config/ghostty/config

echo "herdr"
# Only config.toml: ~/.config/herdr also holds the socket, logs and session snapshots.
link config/herdr/config.toml ~/.config/herdr/config.toml
link scripts/herdr/herdr-nav ~/.local/bin/herdr-nav
link scripts/herdr/herdr-project ~/.local/bin/herdr-project
link scripts/herdr/herdr-tag ~/.local/bin/herdr-tag

echo "diffnav"
link config/diffnav/config.yml ~/.config/diffnav/config.yml

echo "rex"
link config/rex/init.lua ~/.config/rex/init.lua

echo "mddog"
link config/mddog/config.toml ~/.config/mddog/config.toml

echo "zsh"
# .env_variables holds machine-local secrets: copy once, never overwrite
if [ ! -e ~/.env_variables ]; then
  cp -p "$DOTFILES/zsh/.env_variables" ~/
  echo "  copied ~/.env_variables"
fi
install_local_config zsh/.zshrc ~/.zshrc <<'EOF'
source "$HOME/.zshrc.shared"
EOF

echo "tmux"
link tmux/.tmux.conf ~/.tmux.conf
# note: manually set execution permission for the following files
link tmux/dev_env     ~/dev_env
link tmux/lixibox_env ~/lixibox_env

echo "ws (git worktree task manager)"
link ws/ws ~/.local/bin/ws

echo "tmux-sessionizer (prefix+f: open a project in its own tmux session)"
link scripts/tmux-sessionizer ~/.local/bin/tmux-sessionizer
