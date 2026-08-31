#!/usr/bin/env bash
# Install caelestia-settings: launcher command + desktop entry + icon.
# The app itself must live at ~/.config/quickshell/caelestia-settings
# (i.e. clone this repo there), because Quickshell loads it by config name.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPECTED="$HOME/.config/quickshell/caelestia-settings"
if [ "$DIR" != "$EXPECTED" ]; then
    echo "note: app is at $DIR, but Quickshell loads configs from ~/.config/quickshell/"
    echo "      recommended: git clone <this-repo> $EXPECTED"
fi

QS_BIN="$(command -v qs || true)"
if [ -z "$QS_BIN" ]; then
    echo "error: 'qs' (Quickshell) not found in PATH. Install Quickshell first:" >&2
    echo "       https://quickshell.outfoxxed.me" >&2
    exit 1
fi

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications" \
         "$HOME/.local/share/icons/hicolor/scalable/apps"

cp "$DIR/assets/caelestia-settings.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/"

cat > "$HOME/.local/bin/caelestia-settings" <<EOF
#!/bin/sh
exec $QS_BIN -c caelestia-settings
EOF
chmod +x "$HOME/.local/bin/caelestia-settings"

cat > "$HOME/.local/share/applications/caelestia-settings.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Caelestia Settings
Comment=Standalone settings for the Caelestia shell and Hyprland
Exec=caelestia-settings
Icon=caelestia-settings
Terminal=false
Categories=Settings;DesktopSettings;
Keywords=caelestia;quickshell;hyprland;settings;keybinds;
EOF

echo "installed:"
echo "  command : ~/.local/bin/caelestia-settings"
echo "  launcher: Caelestia Settings (in your app launcher)"
echo "run it now: caelestia-settings"
