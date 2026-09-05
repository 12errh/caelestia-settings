pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Caelestia design system, recreated in pure QML for the standalone settings app.
// - Colours: live M3 palette from ~/.local/state/caelestia/scheme.json
// - Tokens: rounding / spacing / font scale from shell.json (appearance.*)
// - Transparency: honours appearance.transparency like the shell does
Singleton {
    id: root

    // ---- M3 palette ----------------------------------------------------------
    function hx(c): string { return `#${c}`; }

    property bool light: false

    property color background: hx("0e0e0e")
    property color onBackground: hx("e6e6e6")
    property color surface: hx("0e0e0e")
    property color surfaceDim: hx("0e0e0e")
    property color surfaceBright: hx("2c2c2c")
    property color surfaceContainerLowest: hx("000000")
    property color surfaceContainerLow: hx("131313")
    property color surfaceContainer: hx("1a1a1a")
    property color surfaceContainerHigh: hx("202020")
    property color surfaceContainerHighest: hx("262626")
    property color onSurface: hx("e6e6e6")
    property color surfaceVariant: hx("262626")
    property color onSurfaceVariant: hx("ababab")
    property color outline: hx("757575")
    property color outlineVariant: hx("484848")
    property color inverseSurface: hx("f9f9f9")
    property color inverseOnSurface: hx("555555")
    property color shadow: hx("000000")
    property color scrim: hx("000000")
    property color primary: hx("c6c6c6")
    property color primaryDim: hx("b8b8b8")
    property color onPrimary: hx("404040")
    property color primaryContainer: hx("474747")
    property color onPrimaryContainer: hx("d0d0d0")
    property color inversePrimary: hx("5f5f5f")
    property color secondary: hx("9e9e9e")
    property color onSecondary: hx("202020")
    property color secondaryContainer: hx("3b3b3b")
    property color onSecondaryContainer: hx("bfbfbf")
    property color tertiary: hx("f4f4f4")
    property color onTertiary: hx("5e5a5f")
    property color tertiaryContainer: hx("eae3e9")
    property color onTertiaryContainer: hx("565258")
    property color error: hx("d78890")
    property color errorDim: hx("a76068")
    property color onError: hx("3f0f17")
    property color errorContainer: hx("71333c")
    property color onErrorContainer: hx("e8a2a9")

    // ---- Transparency (mirrors shell.json appearance.transparency) ------------
    readonly property bool trEnabled: Store.shellConfig?.appearance?.transparency?.enabled ?? false
    readonly property real trBase: Store.shellConfig?.appearance?.transparency?.base ?? 0.85
    readonly property real trLayers: Store.shellConfig?.appearance?.transparency?.layers ?? 0.4

    // Caelestia Colours.layer(): layer 0 = base alpha, layer n = raised + layers alpha
    function layer(c: color, n: int): color {
        if (!trEnabled)
            return c;
        if (n <= 0)
            return Qt.alpha(c, trBase);
        // raise brightness slightly per layer so stacked surfaces stay readable
        const amt = light ? 0 : 0.07 * Math.min(n, 3) * (1 - trLayers);
        return Qt.rgba(
            c.r + (1 - c.r) * amt,
            c.g + (1 - c.g) * amt,
            c.b + (1 - c.b) * amt,
            Math.max(0.35, trLayers)
        );
    }

    // Floating surfaces (dialogs, popups, menus) sit on top of the whole page and
    // must stay legible over whatever is behind them, so they use near-opaque
    // alpha instead of the normal per-layer transparency. Brightness still scales
    // with n so raised panels read the same as Theme.layer().
    function float(c: color, n: int): color {
        if (!trEnabled)
            return c;
        const l = layer(c, n);
        return Qt.rgba(l.r, l.g, l.b, 0.96);
    }

    // The main content "sheet" that settings pages float inside. Shared by the
    // window's sheet and the sticky per-page header so scrolled content occludes.
    function surfacePanel(): color {
        return Theme.float(Theme.surfaceContainerLow, 2);
    }

    function on(c: color): color {
        if (c.hslLightness < 0.5)
            return Qt.hsla(c.hslHue, c.hslSaturation, 0.9, 1);
        return Qt.hsla(c.hslHue, c.hslSaturation, 0.1, 1);
    }

    // ---- Fonts ----------------------------------------------------------------
    readonly property string fontFamily: "Rubik"
    readonly property string monoFamily: "CaskaydiaCove NF"
    readonly property string iconFamily: "Material Symbols Rounded"

    readonly property real fontScale: Store.shellConfig?.appearance?.font?.scale ?? 1
    readonly property real roundScale: Store.shellConfig?.appearance?.rounding?.scale ?? 1
    readonly property real spaceScale: Store.shellConfig?.appearance?.spacing?.scale ?? 1

    // ---- Tokens (mirrors Caelestia plugin defaults, scaled) --------------------
    readonly property int rXSmall: Math.round(4 * roundScale)
    readonly property int rSmall: Math.round(8 * roundScale)
    readonly property int rMedium: Math.round(12 * roundScale)
    readonly property int rLarge: Math.round(16 * roundScale)
    readonly property int rLargeInc: Math.round(20 * roundScale)
    readonly property int rXLarge: Math.round(28 * roundScale)
    readonly property int rXLargeInc: Math.round(32 * roundScale)
    readonly property int rXXLarge: Math.round(48 * roundScale)

    readonly property int sXSmall: Math.round(4 * spaceScale)
    readonly property int sSmall: Math.round(8 * spaceScale)
    readonly property int sMedium: Math.round(12 * spaceScale)
    readonly property int sLarge: Math.round(16 * spaceScale)
    readonly property int sLargeInc: Math.round(20 * spaceScale)
    readonly property int sXLarge: Math.round(28 * spaceScale)
    readonly property int sXLargeInc: Math.round(32 * spaceScale)

    readonly property int pXSmall: Math.round(4 * spaceScale)
    readonly property int pSmall: Math.round(8 * spaceScale)
    readonly property int pMedium: Math.round(12 * spaceScale)
    readonly property int pLarge: Math.round(16 * spaceScale)
    readonly property int pLargeInc: Math.round(20 * spaceScale)
    readonly property int pXLarge: Math.round(28 * spaceScale)

    // Font sizes (px) — Caelestia FontSizeTokens defaults, scaled
    readonly property int fSmall: Math.round(11 * fontScale)
    readonly property int fSmaller: Math.round(12 * fontScale)
    readonly property int fNormal: Math.round(13 * fontScale)
    readonly property int fLarger: Math.round(15 * fontScale)
    readonly property int fLarge: Math.round(18 * fontScale)
    readonly property int fXLarge: Math.round(28 * fontScale)
    readonly property int fHero: Math.round(34 * fontScale)

    // ---- Live scheme loading ----------------------------------------------------
    function loadFromScheme(json): void {
        const c = json?.colours ?? {};
        if (!c.background)
            return;
        light = json.mode === "light";
        background = hx(c.background);
        onBackground = hx(c.onBackground ?? c.background);
        surface = hx(c.surface ?? c.background);
        surfaceDim = hx(c.surfaceDim ?? c.surface ?? c.background);
        surfaceBright = hx(c.surfaceBright ?? c.surface ?? c.background);
        surfaceContainerLowest = hx(c.surfaceContainerLowest ?? c.background);
        surfaceContainerLow = hx(c.surfaceContainerLow ?? c.background);
        surfaceContainer = hx(c.surfaceContainer ?? c.background);
        surfaceContainerHigh = hx(c.surfaceContainerHigh ?? c.background);
        surfaceContainerHighest = hx(c.surfaceContainerHighest ?? c.background);
        onSurface = hx(c.onSurface ?? "e6e6e6");
        surfaceVariant = hx(c.surfaceVariant ?? c.surfaceContainerHighest ?? "262626");
        onSurfaceVariant = hx(c.onSurfaceVariant ?? "ababab");
        outline = hx(c.outline ?? "757575");
        outlineVariant = hx(c.outlineVariant ?? "484848");
        inverseSurface = hx(c.inverseSurface ?? "f9f9f9");
        inverseOnSurface = hx(c.inverseOnSurface ?? "555555");
        shadow = hx(c.shadow ?? "000000");
        scrim = hx(c.scrim ?? "000000");
        primary = hx(c.primary ?? "c6c6c6");
        primaryDim = hx(c.primaryDim ?? c.primary ?? "b8b8b8");
        onPrimary = hx(c.onPrimary ?? "404040");
        primaryContainer = hx(c.primaryContainer ?? "474747");
        onPrimaryContainer = hx(c.onPrimaryContainer ?? "d0d0d0");
        inversePrimary = hx(c.inversePrimary ?? "5f5f5f");
        secondary = hx(c.secondary ?? "9e9e9e");
        onSecondary = hx(c.onSecondary ?? "202020");
        secondaryContainer = hx(c.secondaryContainer ?? "3b3b3b");
        onSecondaryContainer = hx(c.onSecondaryContainer ?? "bfbfbf");
        tertiary = hx(c.tertiary ?? "f4f4f4");
        onTertiary = hx(c.onTertiary ?? "5e5a5f");
        tertiaryContainer = hx(c.tertiaryContainer ?? "eae3e9");
        onTertiaryContainer = hx(c.onTertiaryContainer ?? "565258");
        error = hx(c.error ?? "d78890");
        errorDim = hx(c.errorDim ?? "a76068");
        onError = hx(c.onError ?? "3f0f17");
        errorContainer = hx(c.errorContainer ?? "71333c");
        onErrorContainer = hx(c.onErrorContainer ?? "e8a2a9");
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/caelestia/scheme.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                Theme.loadFromScheme(JSON.parse(text()));
            } catch (e) {}
        }
    }
}
