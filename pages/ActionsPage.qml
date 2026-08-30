import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import ".."
import "../components"

Column {
    id: root
    spacing: 14

    PageHeader { title: "Quick Actions"; subtitle: "Theme, service and maintenance actions" }

    Process {
        id: errorsProc
        stdout: StdioCollector { onStreamFinished: errorsView.text = text === "" ? "(no config errors)" : text }
    }

    Card {
        title: "Theme"
        SettingRow {
            label: "Set wallpaper"
            desc: "Runs 'caelestia wallpaper -f' — the dynamic scheme recolours everything"
            control: PillButton {
                text: "Choose…"
                highlighted: true
                onClicked: fileDialog.open()
            }
        }
        SettingRow {
            label: "Scheme variant"
            desc: "Regenerate the dynamic scheme from the current wallpaper"
            control: PillButton { text: "scheme set dynamic"; onClicked: Quickshell.execDetached(["caelestia", "scheme", "set", "-n", "dynamic"]) }
        }
        SettingRow {
            label: "Open Nexus"
            desc: "The shell's built-in settings"
            control: PillButton { text: "Open"; onClicked: Quickshell.execDetached(["qs", "-c", "caelestia", "ipc", "call", "nexus", "open"]) }
        }
    }

    Card {
        title: "Service"
        SettingRow {
            label: "Restart Caelestia shell"
            desc: "systemctl --user restart caelestia-shell"
            control: PillButton { text: "Restart"; onClicked: Quickshell.execDetached(["systemctl", "--user", "restart", "caelestia-shell.service"]) }
        }
        SettingRow {
            label: "Reload Hyprland"
            desc: "hyprctl reload — applies binds, rules and env"
            control: PillButton { text: "Reload"; highlighted: true; onClicked: State.reloadHyprland() }
        }
        SettingRow {
            label: "Check config errors"
            control: PillButton { text: "Run"; onClicked: errorsProc.command = ["hyprctl", "configerrors"], errorsProc.running = true }
        }
    }

    Card {
        title: "hyprctl configerrors"
        TextArea {
            id: errorsView
            width: parent.width
            height: 110
            text: "(press Run to check)"
            readOnly: true
            wrapMode: Text.WrapAnywhere
            color: Theme.onSurfaceVariant
            font.family: Theme.monoFamily
            font.pixelSize: 10
            background: Rectangle { radius: 12; color: Theme.surfaceHighest }
        }
    }

    FileDialog {
        id: fileDialog
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]
        onAccepted: Quickshell.execDetached(["caelestia", "wallpaper", "-f", selectedFile.toString().replace("file://", "")])
    }
}
