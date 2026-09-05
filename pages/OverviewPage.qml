import QtQuick
import Quickshell
import Quickshell.Io
import ".."
import "../components"

PageBase {
    id: page

    title: "Overview"
    subtitle: "What your shell is running right now"
    icon: "home"

    property string shellVer: "…"
    property string qsVer: "…"
    property string hyprVer: "…"
    property string cfgErr: ""

    // config errors card visibility helper
    readonly property bool hasCfgErr: cfgErr !== "" && cfgErr !== "none"

    Process {
        running: true
        command: ["/usr/lib/caelestia/version", "-s"]
        stdout: StdioCollector { onStreamFinished: shellVer = text.split(",")[0].trim() }
    }
    Process {
        running: true
        command: ["qs", "--version"]
        stdout: StdioCollector { onStreamFinished: qsVer = text.split("(")[0].trim() }
    }
    Process {
        running: true
        command: ["hyprctl", "version"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/Tag:\s*(v[\d.]+)/);
                hyprVer = m ? `Hyprland ${m[1]}` : text.split("\n")[0].trim();
            }
        }
    }
    Process {
        running: true
        command: ["hyprctl", "configerrors"]
        stdout: StdioCollector { onStreamFinished: cfgErr = text.trim() === "" ? "none" : text.trim() }
    }

    SectionHeader { text: "System"; first: true }

    SettingRow {
        first: true
        label: "Caelestia shell"
        subtext: "shell.json provider"
        StyledText {
            text: page.shellVer
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.fSmaller
        }
    }
    SettingRow {
        label: "Quickshell"
        subtext: "QML runtime"
        StyledText {
            text: page.qsVer
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.fSmaller
        }
    }
    SettingRow {
        label: "Hyprland"
        subtext: "compositor"
        StyledText {
            text: page.hyprVer
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.fSmaller
        }
    }
    SettingRow {
        label: "Config errors"
        subtext: hasCfgErr ? "run 'hyprctl configerrors' for details" : "hyprctl configerrors"
        MatIcon {
            text: page.hasCfgErr ? "error" : "check_circle"
            size: 18
            fill: 1
            color: page.hasCfgErr ? Theme.error : Theme.primary
        }
    }
    SettingRow {
        last: true
        label: "Nexus"
        subtext: "The shell's built-in settings app"
        Button {
            text: "Open"
            onClicked: Quickshell.execDetached(["qs", "-c", "caelestia", "ipc", "call", "nexus", "open"])
        }
    }

    SectionHeader { text: "Backups" }

    SettingRow {
        first: true
        last: true
        label: "Automatic backups"
        subtext: "Every save from this app snapshots the file first"
        StyledText {
            text: "~/.config/caelestia-settings-backups"
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.fSmall
        }
    }
}
