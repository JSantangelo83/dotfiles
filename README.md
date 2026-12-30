# dotfiles

My **Arch Linux** setup — window manager, shell, editor, terminal and a pile of
small scripts, all managed with [`dfi`](customscripts/dfi).

> 🐧 Everything here reflects a Hyprland-first workflow with a Qtile fallback,
> tuned for heavy terminal use and keybinding-driven navigation.

## How it's managed

The repo is installed with **`dfi`**, a tiny dotfiles installer driven by
[`.dfirc`](.dfirc). Each line in `.dfirc` maps a path *inside* this repo to a path
*on the system*, e.g.:

```
$HOME/.config/hypr:hypr
$HOME/.zshrc:zsh/.zshrc
```

`dfi` symlinks (or copies) each file into place so the repo stays the single
source of truth. To (re)install:

```bash
./customscripts/dfi
```

## What's inside

| Area        | Tool / config                                             |
| ----------- | --------------------------------------------------------- |
| Compositor  | [Hyprland](hypr) (Wayland), [Qtile](qtile) (X11)          |
| Status bar  | [Waybar](waybar)                                          |
| Widgets     | [EWW](eww), [Aylur's GTK Shell](ags)                      |
| Terminal    | [Kitty](kitty)                                            |
| Shell       | [Zsh](zsh) — aliases, functions, env vars                 |
| Editor      | [Neovim](nvim) (LazyVim-style, Lua config)                |
| Files       | [Ranger](ranger)                                          |
| Display mgr | [LightDM](lightdm)                                        |
| Key remaps  | [evremap](evremap), [xremap](xremap)                      |
| Fonts       | [fonts](fonts)                                            |
| Other       | cron, ssh, httpd, Xresources, custom scripts              |

## Custom scripts

A handful of daily-driver utilities live in [`customscripts`](customscripts):

`dfi`, `colorpicker`, `get_colors.sh`, `extractcolors.py`, `next-wallpaper`,
`lootbox.sh`, `ocr-selection`, `alert-daemon.sh`, `create-desktop`, `svk`, and more.

## Notes

- Personal setup; paths and themes are tailored to my machine. Fork and adapt to taste.
- Not a batteries-included installer — it assumes an existing Arch base install.
