#!/bin/bash
# Mac terminal setup: kitty + zsh (oh-my-zsh, powerlevel10k, plugins) + fastfetch.
# Safe to re-run. Existing files are moved to ~/.mac-terminal-backup/<timestamp>/ before linking.
set -euo pipefail
cd "$(dirname "$0")"
REPO=$PWD
BACKUP=~/.mac-terminal-backup/$(date +%Y%m%d-%H%M%S)

[[ "$(uname)" == Darwin ]] || { echo "This script is for macOS." >&2; exit 1; }

step() { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }

step "Homebrew"
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
fi

step "Packages"
brew install fastfetch lsd bat fzf fd neovim
brew install --cask font-jetbrains-mono-nerd-font
if [[ "${SKIP_KITTY:-0}" != 1 ]]; then brew install --cask kitty; fi

step "Oh My Zsh"
if [[ ! -d ~/.oh-my-zsh ]]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM=${ZSH_CUSTOM:-~/.oh-my-zsh/custom}

clone() { # clone <url> <dir>: clone once, update afterwards
  if [[ -d "$2/.git" ]]; then git -C "$2" pull --ff-only -q; else git clone --depth=1 -q "$1" "$2"; fi
}
step "Powerlevel10k and plugins"
clone https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
clone https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM/plugins/fzf-tab"
clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

link() { # link <repo file> <target>: back up whatever is there, then symlink to the repo
  local src="$REPO/$1" dst="$2"
  [[ "$(readlink "$dst" 2>/dev/null)" == "$src" ]] && return
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP"; mv "$dst" "$BACKUP/"; echo "   backed up $dst"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"; echo "   $dst -> $src"
}
step "Linking config files"
link zshrc ~/.zshrc
link p10k.zsh ~/.p10k.zsh
link kitty/kitty.conf ~/.config/kitty/kitty.conf
link kitty/current-theme.conf ~/.config/kitty/current-theme.conf
link fastfetch/config.jsonc ~/.config/fastfetch/config.jsonc

step "Done"
[[ -d "$BACKUP" ]] && echo "Old files are in $BACKUP"
echo "Open kitty (or a new Terminal tab) to see it. Machine-specific PATHs go in ~/.zshrc.local."
