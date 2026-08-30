# caelestia-settings

**Standalone settings app for the Caelestia shell + Hyprland** — built entirely
on the Quickshell runtime you already have. Zero extra dependencies, and it
themes itself live from your dynamic wallpaper scheme.

![screenshot](assets/screenshot.png)

## What it manages

| Page | What you can change |
|---|---|
| **Overview** | Versions, `hyprctl configerrors` status, one-click Nexus, backup location |
| **Appearance** | Transparency (base/layers), rounding / spacing / animation / font scales, body + mono fonts |
| **Bar & Panels** | Every bar entry and status icon toggle, workspace count, persistent bar, window icons |
| **Idle & Lock** | Lock / screen-off / suspend timeouts, audio + charging inhibition |
| **Keybinds** | Full keybind manager — view config binds, add/delete managed binds, **live conflict detection** |
| **Quick Actions** | Wallpaper picker (recolors everything), scheme re-roll, restart shell, reload Hyprland, configerrors viewer |

Design principles:

- **Non-destructive**: your `hyprland.conf` is never rewritten — the app owns
  `~/.config/hypr/keybinds.conf` and sources it with one line. Every save
  snapshots the original into `~/.config/caelestia-settings-backups/`.
- **Nexus stays**: this app adds what the built-in Nexus settings don't cover
  (keybinds, quick actions) and mirrors the rest of `shell.json`.
- **Theme-native**: reads `~/.local/state/caelestia/scheme.json` at runtime, so
  the app is always dressed in the same M3 palette your wallpaper generates.

## Install

Caelestia users already have the only dependency (Quickshell).

```sh
git clone <this-repo> ~/.config/quickshell/caelestia-settings
~/.config/quickshell/caelestia-settings/install.sh
```

Then run `caelestia-settings` from any app launcher, or:

```sh
caelestia-settings   # = qs -c caelestia-settings
```

To uninstall: delete `~/.config/quickshell/caelestia-settings`, the
`~/.local/bin/caelestia-settings` symlink and the `.desktop` file. Your
`keybinds.conf` remains in `~/.config/hypr/` — remove the `source =` line from
`hyprland.conf` if you no longer want it.

## How keybinds work

- Binds found in `hyprland.conf` are shown read-only ("config").
- Binds you add through the app live in `~/.config/hypr/keybinds.conf`
  ("managed") and take effect on **Save & reload Hyprland**.
- Adding a bind that would collide with an existing one (e.g. a second
  `SUPER+L`) is blocked with a live conflict warning.
- Hand-editing `keybinds.conf` is fine — the app re-reads it on start.

## Requirements

- Quickshell (git) — you have it if you run Caelestia
- Caelestia shell (for `caelestia` CLI actions and the scheme file)
- Hyprland

License: MIT.
