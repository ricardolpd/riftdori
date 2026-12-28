#!/usr/bin/env bash
# riftdori: put the configs in place. Run it again after changing anything in this repo.
# A file you already had is saved once next to it, ending in .before-riftdori
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
conf="${XDG_CONFIG_HOME:-$HOME/.config}"

# Copy a file into place, keeping the first version that wasn't ours
put() {
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" && ! -e "$dst.before-riftdori" ]] && ! cmp -s "$src" "$dst"; then
    cp "$dst" "$dst.before-riftdori"
  fi
  cp "$src" "$dst"
}

echo "Rift, Ghostty and the cheatsheets"
put "$here/config/rift/config.toml" "$conf/rift/config.toml"
put "$here/config/ghostty/config" "$conf/ghostty/config"
put "$here/config/ghostty/themes/nord-riftdori" "$conf/ghostty/themes/nord-riftdori"
mkdir -p "$conf/riftdori/cheatsheets"
cp "$here"/config/cheatsheets/*.json "$conf/riftdori/cheatsheets/"
for c in nd-keys nd-project; do
  put "$here/bin/$c" "$HOME/.local/bin/$c"
  chmod +x "$HOME/.local/bin/$c"
done

echo "tmux"
put "$here/config/tmux/tmux.conf" "$conf/tmux/tmux.conf"
if [[ -f "$HOME/.tmux.conf" ]]; then
  echo "  You have a ~/.tmux.conf, which tmux reads instead. Move it away to use this one."
fi

echo "lazygit"
put "$here/config/lazygit/config.yml" "${XDG_CONFIG_HOME:-$HOME/Library/Application Support}/lazygit/config.yml"

echo "Zsh"
put "$here/shell/riftdori.sh" "$HOME/.zsh-config/riftdori.sh"
rc="$HOME/.zshrc"
line='plugins=(git zsh-autosuggestions zsh-syntax-highlighting fast-syntax-highlighting zsh-autocomplete)'
if [[ ! -e "$rc" ]]; then
  sed "s/^plugins=(git)$/$line/" "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" > "$rc"
elif ! grep -qxF "$line" "$rc"; then
  if grep -qx 'plugins=(git)' "$rc"; then
    cp "$rc" "$rc.before-riftdori" 2>/dev/null || true
    sed -i '' "s/^plugins=(git)$/$line/" "$rc"
  else
    echo "  Your .zshrc has its own plugins line, so I left it. Add these to it:"
    echo "  ${line#plugins=(git }" | sed 's/)$//'
  fi
fi
grep -q 'zsh-config/riftdori.sh' "$rc" || echo 'source $HOME/.zsh-config/riftdori.sh' >> "$rc"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "  Add ~/.local/bin to your PATH for nd-keys" ;; esac

echo "Nord look: dark mode, blue accent (after logging out and in)"
defaults write -g AppleInterfaceStyle Dark
defaults write -g AppleAccentColor -int 4
defaults write -g AppleHighlightColor "0.505882 0.631373 0.756863 Other"

# Nord city view, from the same wallpapers niridori uses
wall="$HOME/Pictures/Wallpapers/nord-city-view.png"
if [[ ! -f "$wall" ]]; then
  echo "Wallpaper"
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  if curl -fsSL -o "$tmp/city.webp" \
    https://raw.githubusercontent.com/omacom/omarchy-themes-backgrounds/v2026.12.25/nord/0-city-view.webp; then
    mkdir -p "$(dirname "$wall")"
    sips -s format png "$tmp/city.webp" --out "$wall" >/dev/null
    echo "  Saved to $wall. Right-click it in Finder > Set Desktop Picture"
  else
    echo "  Couldn't download it, skipped"
  fi
fi

echo "Done. Open a new terminal for the shell changes. mod / (Ctrl+Option+/) shows the keys."
