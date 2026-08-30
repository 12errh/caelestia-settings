pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Live palette from Caelestia's dynamic scheme (~/.local/state/caelestia/scheme.json).
// The app always matches whatever the wallpaper-derived theme currently is.
Singleton {
    id: root

    property var _hex: c => "#" + c
    property string bg: _hex("0e0e0e")
    property string surface: _hex("1a1a1a")
    property string surfaceHigh: _hex("202020")
    property string surfaceHighest: _hex("262626")
    property string onSurface: _hex("e6e6e6")
    property string onSurfaceVariant: _hex("ababab")
    property string outline: _hex("757575")
    property string primary: _hex("c6c6c6")
    property string onPrimary: _hex("404040")
    property string primaryContainer: _hex("474747")
    property string onPrimaryContainer: _hex("d0d0d0")
    property string error: _hex("ffb4ab")
    property string onError: _hex("690005")

    property string fontFamily: "Rubik"
    property string monoFamily: "CaskaydiaCove NF"

    function load(json) {
        const c = json?.colours ?? {};
        if (!c.background)
            return;
        bg = _hex(c.background);
        surface = _hex(c.surfaceContainer ?? c.surface);
        surfaceHigh = _hex(c.surfaceContainerHigh ?? c.surface);
        surfaceHighest = _hex(c.surfaceContainerHighest ?? c.surface);
        onSurface = _hex(c.onSurface ?? "e6e6e6");
        onSurfaceVariant = _hex(c.onSurfaceVariant ?? c.onSurface);
        outline = _hex(c.outline ?? "757575");
        primary = _hex(c.primary ?? c.onSurface);
        onPrimary = _hex(c.onPrimary ?? c.background);
        primaryContainer = _hex(c.primaryContainer ?? c.primary);
        onPrimaryContainer = _hex(c.onPrimaryContainer ?? c.onPrimary);
        error = _hex(c.error ?? "ffb4ab");
        onError = _hex(c.onError ?? c.background);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/caelestia/scheme.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                Theme.load(JSON.parse(text()));
            } catch (e) {}
        }
    }
}
