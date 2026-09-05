import QtQuick
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import ".."
import "../components"

PageBase {
    id: page

    title: "Quick Actions"
    subtitle: "Theme, service and maintenance actions"
    icon: "bolt"

    property string cfgErrText: ""
    readonly property bool hasCfgErr: cfgErrText !== ""

    // Copy the reported errors to the system clipboard. QML has no direct
    // clipboard API, so we route through an off-screen TextEdit, which
    // writes the selection via Qt's clipboard.
    function copyErrors() {
        const t = errorsView.text;
        if (!t)
            return;
        try {
            const input = Qt.createQmlObject("import QtQuick; TextEdit {}", page, "errorCopyProxy");
            input.text = t;
            input.selectAll();
            input.copy();
            input.destroy();
            Store.toast("Config errors copied to clipboard");
        } catch (e) {
            Store.toast("Couldn't copy to clipboard");
        }
    }

    SectionHeader { text: "Theme"; first: true }

    SettingRow {
        first: true
        label: "Set wallpaper"
        subtext: "The dynamic scheme recolours everything"
        Button {
            text: "Choose"
            icon: "wallpaper"
            onClicked: fileDialog.open()
        }
    }
    SettingRow {
        label: "Scheme variant"
        subtext: "Regenerate the dynamic scheme from the current wallpaper"
        Button {
            text: "Set dynamic"
            onClicked: Quickshell.execDetached(["caelestia", "scheme", "set", "-n", "dynamic"])
        }
    }
    SettingRow {
        last: true
        label: "Open Nexus"
        subtext: "The shell's built-in settings"
        Button {
            text: "Open"
            style: 1
            onClicked: Quickshell.execDetached(["qs", "-c", "caelestia", "ipc", "call", "nexus", "open"])
        }
    }

    SectionHeader { text: "Service" }

    SettingRow {
        first: true
        label: "Restart Caelestia shell"
        subtext: "systemctl --user restart caelestia-shell"
        Button {
            text: "Restart"
            icon: "restart_alt"
            onClicked: Quickshell.execDetached(["systemctl", "--user", "restart", "caelestia-shell.service"])
        }
    }
    SettingRow {
        label: "Reload Hyprland"
        subtext: "hyprctl reload — applies binds, rules and env"
        Button {
            text: "Reload"
            style: 1
            icon: "refresh"
            onClicked: Store.reloadHyprland()
        }
    }
    SettingRow {
        last: true
        label: "Check config errors"
        subtext: "hyprctl configerrors"
        Button {
            text: "Run"
            icon: "bug_report"
            onClicked: {
                page.cfgErrText = "";
                errorsProc.running = false;
                errorsProc.command = ["hyprctl", "configerrors"];
                errorsProc.running = true;
            }
        }
    }

    SectionHeader { text: "hyprctl configerrors" }

    Rectangle {
        id: errBox

        property bool checkedOnce: false

        width: parent.width
        height: 150
        radius: Theme.rLarge
        color: Theme.layer(Theme.surfaceContainerLow, 1)
        clip: true

        Row {
            anchors.fill: parent
            anchors.margins: Theme.pMedium
            spacing: Theme.sSmall

            Item {
                width: 18
                height: 18
                visible: errBox.checkedOnce

                MatIcon {
                    anchors.fill: parent
                    text: page.hasCfgErr ? "error" : "check_circle"
                    size: 18
                    fill: 1
                    color: page.hasCfgErr ? Theme.error : Theme.primary
                }
            }

            StyledText {
                id: errorsView
                width: parent.width - (errBox.checkedOnce ? 26 : 0) - (page.hasCfgErr ? 36 : 0)
                height: parent.height
                verticalAlignment: Text.AlignTop
                wrapMode: Text.WrapAnywhere
                text: "Press Run to check your Hyprland config for errors."
                color: Theme.onSurfaceVariant
                font.pixelSize: Theme.fSmall
            }

            Item {
                width: page.hasCfgErr ? 28 : 0
                height: 28
                visible: page.hasCfgErr

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.rSmall
                    color: copyHover.hovered ? Theme.secondaryContainer : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }

                    MatIcon {
                        anchors.fill: parent
                        anchors.margins: 5
                        text: "content_copy"
                        size: 16
                        fill: 1
                        color: copyHover.hovered ? Theme.onSecondaryContainer : Theme.onSurfaceVariant
                    }
                }

                HoverHandler { id: copyHover }
                TapHandler { onTapped: page.copyErrors() }
            }
        }
    }

    Process {
        id: errorsProc
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                errBox.checkedOnce = true;
                page.cfgErrText = t;
                errorsView.text = t === "" ? "No config errors — your Hyprland config is clean." : t;
                errorsView.color = t === "" ? Theme.primary : Theme.error;
                errorsView.font.family = t === "" ? Theme.fontFamily : Theme.monoFamily;
            }
        }
    }

    FileDialog {
        id: fileDialog
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]
        onAccepted: Quickshell.execDetached(["caelestia", "wallpaper", "-f", selectedFile.toString().replace("file://", "")])
    }
}
