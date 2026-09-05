import QtQuick
import ".."
import "../components"

PageBase {
    id: page

    title: "Idle & Lock"
    subtitle: "shell.json · general.idle — Caelestia owns idle, dpms and suspend"
    icon: "bedtime"

    readonly property var defaultTimeouts: [
        { timeout: 180, idleAction: "lock" },
        { timeout: 300, idleAction: "dpms off", returnAction: "dpms on" },
        { timeout: 600, idleAction: ["systemctl", "suspend-then-hibernate"] }
    ]

    function timeoutValue(i, def) {
        const t = Store.getCfg(`general.idle.timeouts.${i}.timeout`, undefined);
        return t ?? def;
    }

    function setTimeoutValue(i, v) {
        const cur = Store.getCfg(`general.idle.timeouts.${i}`, undefined);
        const entry = cur ?? defaultTimeouts[i];
        if (entry)
            Store.setCfg(`general.idle.timeouts.${i}`, Object.assign(JSON.parse(JSON.stringify(entry)), { timeout: v }));
    }

    SectionHeader { text: "Behaviour"; first: true }

    SettingRow {
        first: true
        label: "Lock before sleep"
        subtext: "Always lock when suspending"
        Toggle {
            checked: Store.getCfg("general.idle.lockBeforeSleep", true)
            onToggled: checked => Store.setCfg("general.idle.lockBeforeSleep", checked)
        }
    }
    SettingRow {
        label: "Inhibit when audio is playing"
        subtext: "Don't lock/dim while music or video plays"
        Toggle {
            checked: Store.getCfg("general.idle.inhibitWhenAudio", false)
            onToggled: checked => Store.setCfg("general.idle.inhibitWhenAudio", checked)
        }
    }
    SettingRow {
        last: true
        label: "Inhibit when charging"
        subtext: "Don't lock/dim while plugged in"
        Toggle {
            checked: Store.getCfg("general.idle.inhibitWhenCharging", false)
            onToggled: checked => Store.setCfg("general.idle.inhibitWhenCharging", checked)
        }
    }

    SectionHeader { text: "Timeouts" }

    SettingRow {
        first: true
        label: "Lock after"
        subtext: "Shows the Caelestia lock screen"
        Stepper {
            from: 30; to: 3600; stepSize: 30
            suffix: "s"
            value: page.timeoutValue(0, 180)
            onModified: v => page.setTimeoutValue(0, Math.round(v))
        }
    }
    SettingRow {
        label: "Screen off after"
        subtext: "dpms off (returns on input)"
        Stepper {
            from: 60; to: 7200; stepSize: 60
            suffix: "s"
            value: page.timeoutValue(1, 300)
            onModified: v => page.setTimeoutValue(1, Math.round(v))
        }
    }
    SettingRow {
        last: true
        label: "Suspend after"
        subtext: "suspend-then-hibernate"
        Stepper {
            from: 120; to: 14400; stepSize: 60
            suffix: "s"
            value: page.timeoutValue(2, 600)
            onModified: v => page.setTimeoutValue(2, Math.round(v))
        }
    }
}
