# riftdori: niridori's shell/omarchy-lite.sh, without its Linux-only 'open'.
# omarchy-lite: Omarchy's shell shortcuts for zsh and bash.
# Adapted from Omarchy (MIT, David Heinemeier Hansson).
# Delete or comment out anything you don't want.
case $- in *i*) ;; *) return 0 ;; esac
if [ -n "${ZSH_VERSION:-}" ]; then _ol_shell=zsh; else _ol_shell=bash; fi
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
unalias ls lsa lt lta ff eff n cd zd compress decompress fip dip lip wta wtd tdl 2>/dev/null || true

# --- Files ---
if command -v eza >/dev/null; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi
_ol_bat=bat; command -v bat >/dev/null || _ol_bat=batcat # its name on Ubuntu
if command -v fzf >/dev/null && command -v $_ol_bat >/dev/null; then
  ff() { fzf --preview "$_ol_bat --style=numbers --color=always {}" "$@"; }
  eff() { local file; file=$(ff) && [ -n "$file" ] && "${EDITOR:-nvim}" "$file"; }
fi
# man pages in colour, following the terminal's theme. Your own MANPAGER wins
if [ -z "${MANPAGER:-}" ] && command -v $_ol_bat >/dev/null && command -v col >/dev/null; then
  export MANROFFOPT=-c MANPAGER="sh -c 'col -bx | $_ol_bat --theme=ansi -l man -p'"
fi
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# --- cd that remembers where you've been ---
if command -v zoxide >/dev/null; then
  command -v z >/dev/null || eval "$(zoxide init $_ol_shell)"
  zd() {
    if [ $# -eq 0 ]; then builtin cd ~
    elif [ -d "$1" ] || [ "$1" = - ]; then builtin cd "$1"
    else z "$@" && pwd
    fi
  }
  alias cd='zd'
fi

# --- Tools ---
n() { if [ $# -eq 0 ]; then command nvim .; else command nvim "$@"; fi; }
alias t='tmux attach || tmux new -s Work'
alias lg='lazygit'
alias lzd='lazydocker'

# --- Git (only where nothing else, like oh-my-zsh, defines them) ---
command -v g    >/dev/null || alias g='git'
command -v gcm  >/dev/null || alias gcm='git commit -m'
command -v gcam >/dev/null || alias gcam='git commit -a -m'
command -v gcad >/dev/null || alias gcad='git commit -a --amend'

# Worktrees. Omarchy calls these ga and gd; renamed so they can't be mistaken
# for oh-my-zsh's "git add" and "git diff".
wta() {
  [ -n "${1:-}" ] || { echo "Usage: wta <branch>"; return 1; }
  local dir
  dir="../$(basename "$PWD")--$(printf '%s' "$1" | tr / -)"
  git worktree add -b "$1" "$dir" && builtin cd "$dir"
}
wtd() {
  local here name root branch
  here="$PWD"; name=$(basename "$here"); root="${name%%--*}"
  [ "$root" != "$name" ] || { echo "Not inside a wta worktree"; return 1; }
  gum confirm "Remove worktree $name and its branch? Uncommitted work is lost." || return 1
  branch=$(git branch --show-current)
  builtin cd "../$root" && git worktree remove --force "$here" || return 1
  [ -z "$branch" ] || git branch -D "$branch"
}

# --- Archives ---
compress() { tar -czf "${1%/}.tar.gz" "${1%/}"; }
alias decompress='tar -xzf'

# --- SSH port forwarding: fip host port..., dip port..., lip ---
fip() {
  [ $# -ge 2 ] || { echo "Usage: fip <host> <port> [port...]"; return 1; }
  local host port
  host="$1"; shift
  for port in "$@"; do ssh -f -N -L "$port:localhost:$port" "$host" && echo "Forwarding localhost:$port -> $host:$port"; done
}
dip() {
  [ $# -ge 1 ] || { echo "Usage: dip <port> [port...]"; return 1; }
  local port
  for port in "$@"; do pkill -f "ssh.*-L $port:localhost:$port" && echo "Stopped port $port" || echo "No forwarding on port $port"; done
}
lip() { pgrep -af 'ssh.*-L [0-9]+:localhost:[0-9]+' || echo "No active forwards"; }

# --- tmux layout: editor left, command (e.g. an AI tool) right, shell below ---
tdl() {
  [ -n "${1:-}" ] || { echo "Usage: tdl <command>"; return 1; }
  [ -n "${TMUX:-}" ] || { echo "Start tmux first (t)"; return 1; }
  local editor side
  editor="$TMUX_PANE"
  tmux rename-window -t "$editor" "$(basename "$PWD")"
  tmux split-window -v -l 15% -t "$editor" -c "$PWD"
  side=$(tmux split-window -h -l 30% -t "$editor" -c "$PWD" -P -F '#{pane_id}')
  tmux send-keys -t "$side" "$1" C-m
  tmux send-keys -t "$editor" "${EDITOR:-nvim} ." C-m
  tmux select-pane -t "$editor"
}

# --- Omarchy's prompt. To keep your own, put `export ND_PROMPT=0` above the
# omarchy-lite line in ~/.zshrc ---
if [ "${ND_PROMPT:-${OL_PROMPT:-1}}" != 0 ] && command -v starship >/dev/null; then
  export STARSHIP_CONFIG="${XDG_DATA_HOME:-$HOME/.local/share}/omarchy-lite/shell/starship.toml"
  eval "$(starship init $_ol_shell)"
fi
unset _ol_shell
