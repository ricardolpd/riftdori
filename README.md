# riftdori

The Mac side of [niridori](https://github.com/ricardolpd/niridori): the same keys,
scrolling windows, shell, Neovim and Nord look, so moving between Linux and macOS
doesn't mean learning a second set of shortcuts.

Windows are tiled by [Rift](https://github.com/acsandmann/rift), in its niri-style
scrolling layout: new windows open to the side and the strip slides off the screen.

## Install

Needs [Homebrew](https://brew.sh).

    git clone https://github.com/ricardolpd/riftdori.git
    cd riftdori
    ./install.sh

Then give Rift Accessibility access (System Settings > Privacy & Security >
Accessibility), log out and back in for dark mode and the accent colour, and set
the wallpaper: right-click `~/Pictures/Wallpapers/nord-city-view.png` in Finder >
Set Desktop Picture.

After changing anything in this repo, run `./config.sh` to put it in place.
Files you already had are saved once, ending in `.before-riftdori`.

## Keys

Where niridori uses **Super**, this uses **mod = Ctrl+Option**. Plain Option and
Cmd are left to macOS and apps. Where niridori uses Super+Alt, use mod+Cmd.

| | |
|---|---|
| mod ← → ↑ ↓ (or H J K L) | Focus window |
| mod Shift ← → ↑ ↓ | Move window |
| mod 1–9, mod Shift 1–9 | Workspace, send window to workspace |
| mod U / I | Next / previous workspace |
| mod Tab | See everything |
| mod W, F, T, G, R, C | Close, full screen, float, tabs, cycle widths, center |
| mod - = | Narrower, wider |
| mod [ ] | Stack, unstack |
| mod Return | Ghostty |
| mod Shift B, F, N, M, A, Y, K | Browser, Finder, VS Code, Feishin, Claude, YouTube, k9s |
| mod / | Cheatsheets |
| mod Z | Turn tiling off for this Space, if something misbehaves |

Not the same as on Linux: there are no PgUp/PgDn keys on a Mac laptop (use U / I),
the app launcher is Cmd+Space, and macOS doesn't allow coloured window borders.

## What's in it

- `config/rift/config.toml`: Rift, scrolling layout and the keys above
- `config/ghostty/`: Ghostty with niridori's Nord colours and JetBrains Mono
- `config/cheatsheets/`: Rift, shell, fzf, awk, git, tmux, Neovim (also TypeScript and DiffBandit) and kubectl, shown by `nd-keys`
- `bin/nd-keys`: pick a cheatsheet (`nd-keys`), or show one (`nd-keys nvim`)
- `config/tmux/tmux.conf` and `bin/nd-project`: tmux that works with nvim (the same file as niridori's).
  Ctrl+b f opens a project's session, Ctrl+h j k l move between nvim splits and tmux panes
- `config/lazygit/config.yml`: diffs show the whole file, with colours and line numbers from delta
- `shell/riftdori.sh`: niridori's shell shortcuts (`ff`, `cd name`, `lg`, `n`, ...)

`install.sh` also adds Oh My Zsh with autosuggestions, zsh-autocomplete and syntax
highlighting, and [the same Neovim config](https://github.com/ricardolpd/nvim-config)
as on Linux, each only if you don't have it yet.

The Nord wallpaper is downloaded from
[omarchy-themes-backgrounds](https://github.com/omacom/omarchy-themes-backgrounds),
not stored here.

## License

MIT. The shell shortcuts are adapted from Omarchy (MIT, David Heinemeier Hansson).
