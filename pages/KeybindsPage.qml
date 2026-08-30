import QtQuick
import QtQuick.Controls
import Quickshell
import ".."
import "../components"

Column {
    id: root
    spacing: 14

    property var allBinds: [...(State.systemBinds ?? []), ...(State.managedBinds ?? [])]

    PageHeader {
        title: "Keybinds"
        subtitle: "Your binds from hyprland.conf (read-only) + binds this app manages (keybinds.conf)"
    }

    Row {
        anchors.right: parent.right
        spacing: 10

        PillButton {
            text: "Add bind"
            highlighted: true
            onClicked: addDialog.open()
        }
        PillButton {
            text: "Save & reload Hyprland"
            onClicked: State.saveBinds()
        }
    }

    ScrollView {
        width: parent.width
        height: parent.height - root.spacing - 150
        contentWidth: availableWidth
        clip: true

        ListView {
            id: list
            model: root.allBinds
            spacing: 6
            width: parent.width
            height: parent.height

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: list.width
                height: 52
                radius: 14
                color: modelData.managed ? Theme.surface : Theme.surfaceHigh

                Rectangle {
                    width: 4; height: parent.height - 12
                    radius: 2
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: modelData.managed ? Theme.primary : Theme.outline
                }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 190
                        text: (modelData.mods === "" ? "" : modelData.mods.replace(/\+/g, " + ")) +
                              (modelData.mods ? " + " : "") + modelData.key
                        color: Theme.primary
                        font.pixelSize: 12
                        font.family: Theme.monoFamily
                        elide: Text.ElideRight
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 210 - 80
                        spacing: 1
                        Text {
                            width: parent.width
                            text: modelData.dispatch + (modelData.arg ? "  " + modelData.arg : "")
                            color: Theme.onSurface
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            visible: modelData.desc !== ""
                            text: modelData.desc
                            color: Theme.onSurfaceVariant
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.managed ? "managed" : "config"
                        color: modelData.managed ? Theme.primary : Theme.outline
                        font.pixelSize: 10
                    }
                    PillButton {
                        visible: modelData.managed
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✕"
                        width: 34; height: 30
                        onClicked: {
                            const i = index - State.systemBinds.length;
                            State.managedBinds = State.managedBinds.filter((_, j) => j !== i);
                            State.saveBinds();
                        }
                    }
                }
            }
        }
    }

    Text {
        anchors.right: parent.right
        text: "config binds are edited in hyprland.conf · managed binds live in keybinds.conf"
        color: Theme.outline
        font.pixelSize: 10
    }

    // ---- add dialog -------------------------------------------------------------
    Popup {
        id: addDialog
        anchors.centerIn: parent
        width: 480
        height: 440
        modal: true
        background: Rectangle { radius: 22; color: Theme.surface }

        property string currentMods: {
            let m = [];
            if (modSuper.on) m.push("SUPER");
            if (modShift.on) m.push("SHIFT");
            if (modCtrl.on) m.push("CTRL");
            if (modAlt.on) m.push("ALT");
            return m.join("+");
        }

        contentItem: Column {
            spacing: 12

            Text { text: "Add keybind"; color: Theme.onSurface; font.pixelSize: 15; font.bold: true }

            Row {
                spacing: 8
                PillButton { id: modSuper; property bool on: true; text: "SUPER"; highlighted: on; onClicked: on = !on }
                PillButton { id: modShift; property bool on: false; text: "SHIFT"; highlighted: on; onClicked: on = !on }
                PillButton { id: modCtrl; property bool on: false; text: "CTRL"; highlighted: on; onClicked: on = !on }
                PillButton { id: modAlt; property bool on: false; text: "ALT"; highlighted: on; onClicked: on = !on }
            }

            Row {
                spacing: 10
                Column {
                    spacing: 4
                    Text { text: "Key"; color: Theme.onSurfaceVariant; font.pixelSize: 10 }
                    TextField {
                        id: keyField
                        placeholderText: "L / Return / code:10"
                        font.pixelSize: 12
                        width: 200
                        color: Theme.onSurface
                    }
                }
                Column {
                    spacing: 4
                    Text { text: "Dispatcher"; color: Theme.onSurfaceVariant; font.pixelSize: 10 }
                    Pick { id: dispPick; width: 200; model: ["exec", "workspace", "togglefloating", "killactive", "fullscreen", "movetoworkspacesilent", "pin", "togglespecialworkspace"] }
                }
            }

            Column {
                spacing: 4
                width: parent.width
                Text { text: "Argument"; color: Theme.onSurfaceVariant; font.pixelSize: 10 }
                TextField { id: argField; placeholderText: "command or workspace…"; font.pixelSize: 12; width: parent.width; color: Theme.onSurface }
            }
            Column {
                spacing: 4
                width: parent.width
                Text { text: "Description"; color: Theme.onSurfaceVariant; font.pixelSize: 10 }
                TextField { id: descField; placeholderText: "shown in the list"; font.pixelSize: 12; width: parent.width; color: Theme.onSurface }
            }

            Text {
                width: parent.width
                visible: conflictText !== ""
                text: conflictText
                color: Theme.error
                font.pixelSize: 11
                wrapMode: Text.Wrap
                property string conflictText: {
                    if (keyField.text === "") return "";
                    const c = State.findConflict(addDialog.currentMods, keyField.text);
                    return c ? "Conflict: " + c.mods + "+" + c.key + " is already bound to " +
                               c.dispatch + " " + c.arg + " (" + (c.managed ? "managed" : "in hyprland.conf") + ")" : "";
                }
            }

            Row {
                spacing: 10
                anchors.right: parent.right
                PillButton { text: "Cancel"; onClicked: addDialog.close() }
                PillButton {
                    text: "Add"
                    highlighted: true
                    onClicked: {
                        const conflict = State.findConflict(addDialog.currentMods, keyField.text);
                        if (keyField.text === "" || conflict) return;
                        State.managedBinds = [...State.managedBinds, {
                            mods: addDialog.currentMods,
                            key: keyField.text.toUpperCase(),
                            dispatch: dispPick.currentText,
                            arg: argField.text.trim(),
                            desc: descField.text.trim(),
                            managed: true
                        }];
                        State.saveBinds();
                        addDialog.close();
                    }
                }
            }
        }
    }
}
