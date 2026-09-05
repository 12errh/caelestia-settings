import QtQuick
import QtQuick.Controls
import Quickshell
import ".."
import "../components"

PageBase {
    id: page


    title: "Keybinds"
    subtitle: "Config binds are read-only · managed binds live in keybinds.conf"
    icon: "keyboard_keys"

    function openAdd() {
        addDialog.editIndex = -1;
        addDialog.resetFields();
        addDialog.open();
    }

    function openEdit(i) {
        const b = Store.managedBinds[i];
        if (!b)
            return;
        addDialog.editIndex = i;
        addDialog.loadBind(b);
        addDialog.open();
    }

    // ---- add / edit dialog (in the overlay slot, above the flickable) -------------
    overlay: Popup {
            id: addDialog

            property int editIndex: -1

            anchors.centerIn: parent
            width: 500
            height: 520
            padding: Theme.pLargeInc
            modal: true
            closePolicy: Popup.CloseOnEscape

            background: Rectangle {
                radius: Theme.rXLarge
                // near-opaque floating surface so the form stays readable over
                // the page + window transparency behind it
                color: Theme.float(Theme.surfaceContainer, 2)
                border.width: 1
                border.color: Theme.outlineVariant
            }

            function resetFields() {
                modSuper.on = false;
                modShift.on = false;
                modCtrl.on = false;
                modAlt.on = false;
                keyCapture.keyText = "";
                dispPick.value = "exec";
                argField.text = "";
                descField.text = "";
            }

            function loadBind(b) {
                const mods = (b.mods ?? "").split("+").filter(Boolean);
                modSuper.on = mods.includes("SUPER");
                modShift.on = mods.includes("SHIFT");
                modCtrl.on = mods.includes("CTRL");
                modAlt.on = mods.includes("ALT");
                keyCapture.keyText = b.key ?? "";
                dispPick.value = b.dispatch ?? "exec";
                argField.text = b.arg ?? "";
                descField.text = b.desc ?? "";
            }

            // start with the key field focused so the combo can be pressed
            // straight away, then jump to the argument field once captured
            onOpened: keyCapture.forceActiveFocus()

            readonly property string currentMods: {
                let m = [];
                if (modSuper.on) m.push("SUPER");
                if (modShift.on) m.push("SHIFT");
                if (modCtrl.on) m.push("CTRL");
                if (modAlt.on) m.push("ALT");
                return m.join("+");
            }

            contentItem: Column {
                spacing: Theme.sMedium

                StyledText {
                    text: addDialog.editIndex >= 0 ? "Edit keybind" : "Add keybind"
                    font.pixelSize: Theme.fLarger
                    font.weight: Font.Medium
                }

                // key capture: click, then press the combo
                Column {
                    width: parent.width
                    spacing: Theme.sXSmall

                    StyledText {
                        text: "Key — click the field, then press the combination"
                        color: Theme.onSurfaceVariant
                        font.pixelSize: Theme.fSmall
                    }

                    KeyCapture {
                        id: keyCapture
                        width: parent.width

                        onModsChanged: {
                            const mods = keyCapture.mods;
                            modSuper.on = mods.includes("SUPER");
                            modShift.on = mods.includes("SHIFT");
                            modCtrl.on = mods.includes("CTRL");
                            modAlt.on = mods.includes("ALT");
                        }

                        onCaptured: argField.forceActiveFocus()
                    }
                }

                Row {
                    spacing: Theme.sXSmall

                    ModToggle { id: modSuper; label: "SUPER" }
                    ModToggle { id: modShift; label: "SHIFT" }
                    ModToggle { id: modCtrl; label: "CTRL" }
                    ModToggle { id: modAlt; label: "ALT" }
                }

                Row {
                    spacing: Theme.sMedium

                    Column {
                        spacing: Theme.sXSmall

                        StyledText {
                            text: "Dispatcher"
                            color: Theme.onSurfaceVariant
                            font.pixelSize: Theme.fSmall
                        }
                        Pick {
                            id: dispPick
                            width: 210
                            model: ["exec", "workspace", "togglefloating", "killactive", "fullscreen", "movetoworkspacesilent", "pin", "togglespecialworkspace"]
                            value: "exec"
                        }
                    }
                    Column {
                        spacing: Theme.sXSmall

                        StyledText {
                            text: "Argument"
                            color: Theme.onSurfaceVariant
                            font.pixelSize: Theme.fSmall
                        }
                        TextField {
                            id: argField
                            width: 220
                            placeholder: "command or workspace…"
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: Theme.sXSmall

                    StyledText {
                        text: "Description"
                        color: Theme.onSurfaceVariant
                        font.pixelSize: Theme.fSmall
                    }
                    TextField {
                        id: descField
                        width: parent.width
                        placeholder: "shown in the list"
                    }
                }

                StyledText {
                    id: conflictText

                    width: parent.width
                    visible: conflictText.conflict !== ""
                    text: conflictText.conflict
                    color: Theme.error
                    font.pixelSize: Theme.fSmall
                    wrapMode: Text.Wrap

                    readonly property string conflict: {
                        if (keyCapture.keyText === "")
                            return "";
                        const c = Store.findConflict(addDialog.currentMods, keyCapture.keyText, addDialog.editIndex >= 0 ? (Store.systemBinds.length + addDialog.editIndex) : undefined);
                        return c ? `Already bound to ${c.dispatch} ${c.arg} (${c.managed ? "managed" : "in hyprland.conf"})` : "";
                    }
                }

                Row {
                    spacing: Theme.sSmall
                    anchors.right: parent.right

                    Button {
                        text: "Cancel"
                        style: 2
                        onClicked: addDialog.close()
                    }
                    Button {
                        text: addDialog.editIndex >= 0 ? "Save" : "Add"
                        onClicked: {
                            const conflict = Store.findConflict(addDialog.currentMods, keyCapture.keyText, addDialog.editIndex >= 0 ? (Store.systemBinds.length + addDialog.editIndex) : undefined);
                            if (keyCapture.keyText === "" || conflict)
                                return;
                            const bind = {
                                mods: addDialog.currentMods,
                                key: keyCapture.keyText.toUpperCase(),
                                dispatch: dispPick.value,
                                arg: argField.text.trim(),
                                desc: descField.text.trim(),
                                managed: true
                            };
                            if (addDialog.editIndex >= 0) {
                                const list = [...Store.managedBinds];
                                list[addDialog.editIndex] = bind;
                                Store.managedBinds = list;
                            } else {
                                Store.managedBinds = [...Store.managedBinds, bind];
                            }
                            Store.saveBinds();
                            addDialog.close();
                        }
                    }
                }
            }
        }

    // action bar
    Row {
        width: parent.width
        spacing: Theme.sSmall

        Item { width: parent.width - actions.width - parent.spacing; height: 1 }

        Row {
            id: actions
            spacing: Theme.sSmall

            Button {
                text: "Add bind"
                icon: "add"
                onClicked: page.openAdd()
            }
            Button {
                text: "Save & reload"
                style: 1
                onClicked: Store.saveBinds()
            }
        }
    }

    SectionHeader { text: "Bindings" }

    // full list — scrolls with the page
    Column {
        width: parent.width
        spacing: Theme.sSmall

        Repeater {
            model: {
                const all = [...(Store.systemBinds ?? []), ...(Store.managedBinds ?? [])];
                return all;
            }

            delegate: Rectangle {
                id: bindRow

                required property var modelData
                required property int index

                readonly property int managedIdx: index - (Store.systemBinds ?? []).length

                width: parent.width
                height: 60
                radius: Theme.rMedium
                color: bindRow.modelData.managed
                       ? Theme.layer(Theme.surfaceContainerHigh, 2)
                       : Theme.layer(Theme.surfaceContainerLow, 1)

                Behavior on color { ColorAnimation { duration: 200 } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.pMedium
                    anchors.rightMargin: Theme.pSmall
                    spacing: Theme.sMedium

                    Rectangle {
                        width: 4
                        radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: bindRow.modelData.managed ? Theme.primary : Theme.outline
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 180
                        text: (bindRow.modelData.mods ? bindRow.modelData.mods.replace(/\+/g, " + ") + " " : "") + bindRow.modelData.key
                        color: Theme.primary
                        font.family: Theme.monoFamily
                        font.pixelSize: Theme.fSmaller
                        elide: Text.ElideRight
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 180 - 74 - 74 - parent.spacing * 3
                        spacing: Theme.sXSmall

                        StyledText {
                            width: parent.width
                            text: bindRow.modelData.dispatch + (bindRow.modelData.arg ? " " + bindRow.modelData.arg : "")
                            font.pixelSize: Theme.fSmaller
                            elide: Text.ElideRight
                        }
                        StyledText {
                            width: parent.width
                            visible: bindRow.modelData.desc !== ""
                            text: bindRow.modelData.desc
                            color: Theme.outline
                            font.pixelSize: Theme.fSmall
                            elide: Text.ElideRight
                        }
                    }

                    StyledText {
                        width: 62
                        anchors.verticalCenter: parent.verticalCenter
                        text: bindRow.modelData.managed ? "managed" : "config"
                        color: bindRow.modelData.managed ? Theme.primary : Theme.outline
                        font.pixelSize: Theme.fSmall
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Item {
                        width: 62
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter

                        Row {
                            anchors.centerIn: parent
                            spacing: Theme.sXSmall

                            visible: bindRow.modelData.managed

                            Rectangle {
                                width: 32
                                height: 32
                                radius: Theme.rSmall
                                color: editHover.hovered ? Theme.secondaryContainer : "transparent"

                                HoverHandler { id: editHover }

                                MatIcon {
                                    anchors.fill: parent
                                    anchors.margins: 7
                                    text: "edit"
                                    size: 16
                                    fill: 1
                                    color: Theme.onSurfaceVariant
                                }
                                TapHandler { onTapped: page.openEdit(bindRow.managedIdx) }
                            }

                            Rectangle {
                                width: 32
                                height: 32
                                radius: Theme.rSmall
                                color: delHover.hovered ? Theme.errorContainer : "transparent"

                                HoverHandler { id: delHover }

                                MatIcon {
                                    anchors.fill: parent
                                    anchors.margins: 7
                                    text: "close"
                                    size: 16
                                    fill: 1
                                    color: delHover.hovered ? Theme.onErrorContainer : Theme.onSurfaceVariant
                                }
                                TapHandler {
                                    onTapped: {
                                        Store.managedBinds = Store.managedBinds.filter((_, j) => j !== bindRow.managedIdx);
                                        Store.saveBinds();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        StyledText {
            visible: !(Store.systemBinds ?? []).length && !(Store.managedBinds ?? []).length
            width: parent.width
            topPadding: Theme.pLarge
            horizontalAlignment: Text.AlignHCenter
            text: "No keybinds found"
            color: Theme.outline
            font.pixelSize: Theme.fSmaller
        }
    }

    component ModToggle: Button {
        id: mt

        property bool on: false
        property string label: ""

        text: mt.label
        style: mt.on ? 0 : 1
        onClicked: mt.on = !mt.on
    }
}
