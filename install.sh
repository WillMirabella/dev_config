#!/usr/bin/env bash
# Link configs into place and install tmux plugins. Safe to rerun.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# link <source in repo> <target>: existing non-matching targets are moved to <target>.bak.<time>
link() {
  local src="$repo/$1" dst="$2"
  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then
    echo "ok      $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local bak="$dst.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$bak"
    echo "backup  $dst -> $bak"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked  $dst -> $src"
}

link nvim ~/.config/nvim
link tmux/tmux.conf ~/.tmux.conf

tpm=~/.tmux/plugins/tpm
if [ ! -d "$tpm" ]; then
  git clone -q https://github.com/tmux-plugins/tpm "$tpm"
  echo "cloned  $tpm"
fi
if command -v tmux >/dev/null; then
  "$tpm/bin/install_plugins" >/dev/null && echo "ok      tmux plugins"
else
  echo "skip    tmux plugins (tmux not installed)"
fi
