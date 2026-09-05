import QtQuick
import ".."
import "../components"

PageBase {
    id: page

    title: "Appearance"
    subtitle: "shell.json · the shell reloads live when you save"
    icon: "palette"

    SectionHeader { text: "Transparency"; first: true }

    SettingRow {
        first: true
        label: "Enable transparency"
        subtext: "Applies to the shell's surfaces"
        Toggle {
            checked: Store.getCfg("appearance.transparency.enabled", false)
            onToggled: checked => Store.setCfg("appearance.transparency.enabled", checked)
        }
    }
    SettingRow {
        label: "Base"
        subtext: "Desktop background opacity"
        Stepper {
            from: 0; to: 100; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.transparency.base", 0.85) * 100)
            onModified: v => Store.setCfg("appearance.transparency.base", v / 100)
        }
    }
    SettingRow {
        last: true
        label: "Layers"
        subtext: "Bar / drawer opacity"
        Stepper {
            from: 0; to: 100; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.transparency.layers", 0.4) * 100)
            onModified: v => Store.setCfg("appearance.transparency.layers", v / 100)
        }
    }

    SectionHeader { text: "Scales" }

    SettingRow {
        first: true
        label: "Rounding"
        subtext: "Corner radius scale"
        Stepper {
            from: 0; to: 400; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.rounding.scale", 1) * 100)
            onModified: v => Store.setCfg("appearance.rounding.scale", v / 100)
        }
    }
    SettingRow {
        label: "Spacing"
        subtext: "Layout spacing scale"
        Stepper {
            from: 0; to: 400; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.spacing.scale", 1) * 100)
            onModified: v => Store.setCfg("appearance.spacing.scale", v / 100)
        }
    }
    SettingRow {
        label: "Animation duration"
        subtext: "Higher is slower and smoother"
        Stepper {
            from: 0; to: 500; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.anim.durations.scale", 1) * 100)
            onModified: v => Store.setCfg("appearance.anim.durations.scale", v / 100)
        }
    }
    SettingRow {
        last: true
        label: "Font size"
        subtext: "Text scale across the shell"
        Stepper {
            from: 50; to: 200; stepSize: 5
            suffix: "%"
            value: Math.round(Store.getCfg("appearance.font.scale", 1) * 100)
            onModified: v => Store.setCfg("appearance.font.scale", v / 100)
        }
    }

    SectionHeader { text: "Fonts" }

    SettingRow {
        first: true
        label: "Body font"
        subtext: "Used for general UI text"
        FontField { path: "appearance.font.body.family" }
    }
    SettingRow {
        last: true
        label: "Mono font"
        subtext: "Used for code and keys"
        FontField { path: "appearance.font.mono.family" }
    }

    component FontField: TextField {
        id: ff
        property string path: ""
        width: 200
        placeholder: "family name"
        text: Store.getCfg(ff.path, "")
        onAccepted: t => {
            Store.setCfg(ff.path, t.trim());
            ff.focus = false;
        }
    }
}
