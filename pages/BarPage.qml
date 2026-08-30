import QtQuick
import QtQuick.Controls
import ".."
import "../components"

Column {
    id: root
    spacing: 14

    PageHeader { title: "Bar & Panels"; subtitle: "shell.json · bar layout, workspaces, status icons" }

    function toggleIn(path, id, key) {
        const arr = path;
        for (let i = 0; i < arr.length; i++)
            if (arr[i].id === id) { arr[i][key] = !arr[i][key]; State.saveShell(); return; }
    }

    function isIn(path, id, key) {
        for (let i = 0; i < path.length; i++)
            if (path[i].id === id) return !!path[i][key];
        return false;
    }

    ScrollView {
        width: parent.width
        height: parent.height - root.spacing - 40
        contentWidth: availableWidth
        clip: true

        Column {
            width: parent.width
            spacing: 14

            Card {
                title: "Bar entries (top to bottom)"
                Repeater {
                    model: ["logo", "workspaces", "activeWindow", "tray", "clock", "statusIcons", "power"]
                    delegate: SettingRow {
                        required property string modelData
                        label: modelData
                        control: Toggle {
                            checked: root.isIn(State.shellConfig?.bar?.entries ?? [], modelData, "enabled")
                            onToggled: root.toggleIn(State.shellConfig?.bar.entries, modelData, "enabled")
                        }
                    }
                }
            }

            Card {
                title: "Status icons"
                Repeater {
                    model: ["network", "bluetooth", "battery", "lockStatus", "audio", "microphone", "kbLayout"]
                    delegate: SettingRow {
                        required property string modelData
                        label: modelData
                        control: Toggle {
                            checked: root.isIn(State.shellConfig?.bar?.statusIcons ?? [], modelData, "enabled")
                            onToggled: root.toggleIn(State.shellConfig?.bar.statusIcons, modelData, "enabled")
                        }
                    }
                }
            }

            Card {
                title: "Workspaces"
                SettingRow {
                    label: "Shown workspaces"
                    control: NumBox {
                        from: 1; to: 10
                        value: State.shellConfig?.bar?.workspaces?.shown ?? 5
                        onValueModified: { State.setCfg("bar.workspaces.shown", value); }
                    }
                }
                SettingRow {
                    label: "Persistent bar"
                    desc: "Keep the bar visible while no windows are open"
                    control: Toggle {
                        checked: State.shellConfig?.bar?.persistent ?? true
                        onToggled: { State.setCfg("bar.persistent", checked); }
                    }
                }
                SettingRow {
                    label: "Show on hover"
                    control: Toggle {
                        checked: State.shellConfig?.bar?.showOnHover ?? false
                        onToggled: { State.setCfg("bar.showOnHover", checked); }
                    }
                }
                SettingRow {
                    label: "Show window icons"
                    control: Toggle {
                        checked: State.shellConfig?.bar?.workspaces?.showWindows ?? false
                        onToggled: { State.setCfg("bar.workspaces.showWindows", checked); }
                    }
                }
            }
        }
    }
}
