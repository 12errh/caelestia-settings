import QtQuick
import Quickshell.Io
import ".."
import "../components"

Column {
    spacing: 14

    PageHeader { title: "Overview"; subtitle: "What your shell is running right now" }

    property string shellVer: "…"
    property string qsVer: "…"
    property string hyprVer: "…"
    property string cfgErr: "…"

    Process {
        command: ["/usr/lib/caelestia/version", "-s"]
        stdout: StdioCollector { onStreamFinished: shellVer = text.trim() }
    }
    Process {
        command: ["qs", "--version"]
        stdout: StdioCollector { onStreamFinished: qsVer = text.split("\n")[0].trim() }
    }
    Process {
        command: ["hyprctl", "version"]
        stdout: StdioCollector { onStreamFinished: hyprVer = text.split("\n")[0].trim() }
    }
    Process {
        command: ["hyprctl", "configerrors"]
        stdout: StdioCollector { onStreamFinished: cfgErr = text.trim() === "" ? "none" : text.trim() }
    }

    // replace first card content (rebuild inside)
    Card {
        id: sysCard
        title: "System"
        SettingRow { label: "Caelestia shell"; desc: "shell.json provider"; control: Text { text: shellVer; color: Theme.onSurfaceVariant; font.pixelSize: 12 } }
        SettingRow { label: "Quickshell"; desc: "QML runtime"; control: Text { text: qsVer; color: Theme.onSurfaceVariant; font.pixelSize: 12 } }
        SettingRow { label: "Hyprland"; desc: "compositor"; control: Text { text: hyprVer; color: Theme.onSurfaceVariant; font.pixelSize: 12 } }
        SettingRow {
            label: "Config errors"
            desc: "hyprctl configerrors"
            control: Text { text: cfgErr; color: cfgErr === "none" ? Theme.primary : Theme.error; font.pixelSize: 12 }
        }
        SettingRow {
            label: "Nexus (built-in settings)"
            desc: "The shell's own settings app"
            control: PillButton { text: "Open"; highlighted: true; onClicked: Quickshell.execDetached(["qs", "-c", "caelestia", "ipc", "call", "nexus", "open"]) }
        }
    }

    Card {
        title: "Backups"
        SettingRow {
            label: "Automatic backups"
            desc: "Every save from this app snapshots the file first"
            control: Text { text: "~/.config/caelestia-settings-backups"; color: Theme.onSurfaceVariant; font.pixelSize: 11 }
        }
    }
}
