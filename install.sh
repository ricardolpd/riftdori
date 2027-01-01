#!/usr/bin/env bash
# riftdori: install the apps and tools, Oh My Zsh and Neovim, then run config.sh.
# Safe to run again: it skips whatever is already there.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"

if ! command -v brew >/dev/null; then
  echo "This needs Homebrew first: https://brew.sh" >&2
  exit 1
fi

echo "Installing apps and tools with Homebrew"
brew tap acsandmann/tap
brew install acsandmann/tap/rift
brew install neovim tree-sitter-cli tmux git jq fzf bat eza zoxide ripgrep fd lazygit git-delta starship k9s
brew install --cask ghostty font-jetbrains-mono

# Oh My Zsh with the same plugins as niridori. Built aside, so a failed download leaves nothing half done
omz="$HOME/.oh-my-zsh"
plugins=(zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting
  zdharma-continuum/fast-syntax-highlighting marlonrichert/zsh-autocomplete)
if [[ ! -e "$omz" ]]; then
  echo "Installing Oh My Zsh"
  tmp=$(mktemp -d "$HOME/.oh-my-zsh.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$tmp/omz"
  mv "$tmp/omz" "$omz"
fi
for p in "${plugins[@]}"; do
  dir="$omz/custom/plugins/${p#*/}"
  [[ -e "$dir" ]] || git clone -q --depth 1 "https://github.com/$p.git" "$dir"
done

# Neovim: the same LazyVim config as on Linux, only if there is none yet.
# Plugins download the first time nvim opens
nvim="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if [[ ! -e "$nvim" ]]; then
  echo "Installing the Neovim config"
  git clone -q https://github.com/ricardolpd/nvim-config.git "$nvim"
fi

"$here/config.sh"

# Rift starts at login from here on
rift service install >/dev/null || true
rift service start >/dev/null || true

echo "Done. Rift needs Accessibility access: System Settings > Privacy & Security > Accessibility."
