import QtQuick
import QtQuick.Controls
import ".."
import "../components"

Column {
    id: root
    spacing: 14

    function ensureIdle() {
        const c = State.shellConfig;
        if (!c.general) c.general = {};
        if (!c.general.idle) c.general.idle = { timeouts: [] };
    }
    function timeout(i, def) {
        const t = State.shellConfig?.general?.idle?.timeouts?.[i];
        return t ? t.timeout : def;
    }
    function setTimeout_(i, v) {
        root.ensureIdle();
        const t = State.shellConfig.general.idle.timeouts;
        if (!t[i])
            t[i] = [{ timeout: 180, idleAction: "lock" },
                    { timeout: 300, idleAction: "dpms off", returnAction: "dpms on" },
                    { timeout: 600, idleAction: ["systemctl", "suspend-then-hibernate"] }][i];
        t[i].timeout = v;
        State.saveShell();
    }

    PageHeader { title: "Idle & Lock"; subtitle: "shell.json · general.idle — Caelestia owns idle, dpms and suspend" }

    ScrollView {
        width: parent.width
        height: parent.height - root.spacing - 40
        contentWidth: availableWidth
        clip: true

        Column {
            width: parent.width
            spacing: 14

            Card {
                title: "Behaviour"
                SettingRow {
                    label: "Lock before sleep"
                    control: Toggle {
                        checked: State.shellConfig?.general?.idle?.lockBeforeSleep ?? true
                        onToggled: State.setCfg("general.idle.lockBeforeSleep", checked)
                    }
                }
                SettingRow {
                    label: "Inhibit when audio is playing"
                    desc: "Don't lock/dim while music or video plays"
                    control: Toggle {
                        checked: State.shellConfig?.general?.idle?.inhibitWhenAudio ?? false
                        onToggled: State.setCfg("general.idle.inhibitWhenAudio", checked)
                    }
                }
                SettingRow {
                    label: "Inhibit when charging"
                    control: Toggle {
                        checked: State.shellConfig?.general?.idle?.inhibitWhenCharging ?? false
                        onToggled: State.setCfg("general.idle.inhibitWhenCharging", checked)
                    }
                }
            }

            Card {
                title: "Timeouts (seconds)"
                SettingRow {
                    label: "Lock after"
                    desc: "Shows the Caelestia lock screen"
                    control: NumBox {
                        from: 30; to: 3600; stepSize: 30
                        value: root.timeout(0, 180)
                        onValueModified: root.setTimeout_(0, value)
                    }
                }
                SettingRow {
                    label: "Screen off after"
                    desc: "dpms off (return: dpms on)"
                    control: NumBox {
                        from: 60; to: 7200; stepSize: 60
                        value: root.timeout(1, 300)
                        onValueModified: root.setTimeout_(1, value)
                    }
                }
                SettingRow {
                    label: "Suspend after"
                    desc: "suspend-then-hibernate"
                    control: NumBox {
                        from: 120; to: 14400; stepSize: 60
                        value: root.timeout(2, 600)
                        onValueModified: root.setTimeout_(2, value)
                    }
                }
            }
        }
    }
}
