#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# 1. Install Homebrew dependencies
if command -v brew >/dev/null 2>&1; then
  brew bundle --file=Brewfile
else
  echo "Homebrew not found — install it first: https://brew.sh" >&2
  exit 1
fi

# 2. Install the Helix language servers that come from npm and rustup.
#    TypeScript stays on 5.x, the version typescript-language-server was tested with here.
npm install -g typescript@5 typescript-language-server @astrojs/language-server \
  vscode-langservers-extracted bash-language-server
if command -v rustup >/dev/null 2>&1; then
  rustup component add rust-analyzer
fi

# 3. Symlink dotfiles with GNU Stow (explicit package list)
PACKAGES=(btop ghostty git helix nvim p10k tmux yazi zsh)
stow -v "${PACKAGES[@]}"

echo "Done. Restart your shell (or 'exec zsh'). In tmux, press prefix+I to install plugins; Neovim installs plugins on first launch."
