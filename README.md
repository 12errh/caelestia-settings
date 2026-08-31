# Caelestia Settings

**A standalone Material You settings app for the [Caelestia](https://github.com/caelestia-dots/shell) shell and [Hyprland](https://hyprland.org).**

Built entirely on the [Quickshell](https://quickshell.outfoxxed.me) QML runtime — zero extra dependencies.
It themes itself live from your wallpaper-generated dynamic scheme and follows your
`shell.json` appearance settings (transparency, rounding, spacing, fonts), so it always
looks native to your setup.

![Overview](assets/page1.png)

## Pages

| Page | Screenshot | What you can change |
|---|---|---|
| **Overview** | [![Overview](assets/page1.png)](assets/page1.png) | Caelestia / Quickshell / Hyprland versions, Hyprland config-error status, one-click Nexus, backup location |
| **Appearance** | [![Appearance](assets/page2.png)](assets/page2.png) | Transparency (base/layers), rounding / spacing / animation / font scales, body + mono font families |
| **Bar & Panels** | [![Bar & Panels](assets/page3.png)](assets/page3.png) | Every bar entry toggle, workspaces, popouts, clock, active-window options |
| **Idle & Lock** | [![Idle & Lock](assets/page4.png)](assets/page4.png) | Lock / screen-off / suspend timeouts, audio + charging inhibition, lock-before-sleep |
| **Keybinds** | [![Keybinds](assets/page5.png)](assets/page5.png) | Full keybind manager — view config binds, add/edit/delete managed binds with **press-to-capture** key input and **live conflict detection** |
| **Quick Actions** | [![Quick Actions](assets/page6.png)](assets/page6.png) | Wallpaper picker (recolours everything), scheme re-roll, restart shell, reload Hyprland, config-error checker |

## Highlights

- **Theme-native** — reads `~/.local/state/caelestia/scheme.json` at runtime and applies the
  same M3 palette your wallpaper generates. Change your wallpaper and the app recolours itself.
- **Config-honest** — honours `appearance.transparency`, `rounding`, `spacing` and `font`
  scales from your `shell.json`, so the app matches your shell's look exactly.
- **Non-destructive** — your `hyprland.conf` is never rewritten. The app owns
  `~/.config/hypr/keybinds.conf` and sources it with a single line. Every save snapshots
  the original file into `~/.config/caelestia-settings-backups/`.
- **Press-to-capture keybinds** — click the key field and just press the combination;
  modifiers (SUPER/SHIFT/CTRL/ALT) fill in automatically. Live conflict warnings block
  colliding binds before they bite.
- **Nexus stays** — this app covers what the built-in [Nexus](https://github.com/caelestia-dots/shell)
  settings don't (keybinds, quick actions) and mirrors the rest of `shell.json`.

## Requirements

- [Quickshell](https://quickshell.outfoxxed.me) (git builds supported; tested on 0.3.1)
- [Caelestia shell](https://github.com/caelestia-dots/shell) (for `shell.json` and the `caelestia` CLI)
- [Hyprland](https://hyprland.org)
- Fonts: Rubik, CaskaydiaCove NF, Material Symbols Rounded (all ship with Caelestia)

## Install

Caelestia users already have the only dependency (Quickshell).

```sh
git clone https://github.com/12errh/caelestia-settings.git ~/.config/quickshell/caelestia-settings
~/.config/quickshell/caelestia-settings/install.sh
```

The install script creates:

- `caelestia-settings` command in `~/.local/bin`
- a `.desktop` entry (searchable as **Caelestia Settings** in any app launcher)
- the app icon in `~/.local/share/icons`

Then launch it from your app launcher, or:

```sh
caelestia-settings          # = qs -c caelestia-settings
```

## Usage

- Changes to `shell.json` are saved with a short debounce — the Caelestia shell reloads
  them live.
- Keybind changes are written to `~/.config/hypr/keybinds.conf` and applied on
  **Save & reload Hyprland**.

### How keybinds work

- Binds found in `hyprland.conf` are shown read-only ("config").
- Binds you add or edit through the app live in `~/.config/hypr/keybinds.conf`
  ("managed") and take effect on **Save & reload Hyprland**.
- Adding a bind that would collide with an existing one (e.g. a second `SUPER+L`)
  is blocked with a live conflict warning.
- Hand-editing `keybinds.conf` is fine — the app re-reads it on start.

### CLI / IPC

The app exposes IPC handlers, so you can script it:

```sh
qs -c caelestia-settings ipc call window maximize
qs -c caelestia-settings ipc call window toast "hello"
qs -c caelestia-settings ipc call config get bar.persistent
qs -c caelestia-settings ipc call config set bar.persistent false
```

## Uninstall

Delete `~/.config/quickshell/caelestia-settings`, the `~/.local/bin/caelestia-settings`
launcher and the `.desktop` file. Your `keybinds.conf` remains in `~/.config/hypr/` —
remove the `source =` line from `hyprland.conf` if you no longer want it.

## License

[MIT](LICENSE)
