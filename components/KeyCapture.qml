import QtQuick
import ".."

// Press-to-capture key field: click to focus, press a key combination.
// Fills mods (SUPER/SHIFT/CTRL/ALT) and the key name automatically.
Rectangle {
    id: root

    property string keyText: ""
    property var mods: []
    signal captured(string mods, string key)

    width: implicitWidth
    height: implicitHeight
    implicitWidth: 240
    implicitHeight: Theme.fSmaller + Theme.pMedium * 2 + 6
    radius: Theme.rSmall
    color: Theme.layer(Theme.surfaceContainerHighest, 2)
    border.width: root.activeFocus ? 2 : captureHover.hovered ? 1 : 0
    border.color: Theme.primary

    Behavior on color { ColorAnimation { duration: 200 } }
    Behavior on border.width { NumberAnimation { duration: 100 } }

    readonly property bool hasCombo: root.mods.length + (root.keyText ? 1 : 0) > 0

    readonly property var modNames: ({
        [Qt.MetaModifier]: "SUPER",
        [Qt.ShiftModifier]: "SHIFT",
        [Qt.ControlModifier]: "CTRL",
        [Qt.AltModifier]: "ALT"
    })

    // Map a Qt key code to the name Hyprland expects. Mapping from the key
    // code rather than event.text because Quickshell can deliver key events
    // with an empty text payload — relying on text made letters and digits
    // silently never register.
    function keyName(key): string {
        // A-Z and 0-9: Qt uses ASCII codes for these
        if (key >= Qt.Key_A && key <= Qt.Key_Z)
            return String.fromCharCode(key);
        if (key >= Qt.Key_0 && key <= Qt.Key_9)
            return String.fromCharCode(key);
        if (key >= Qt.Key_F1 && key <= Qt.Key_F35)
            return "F" + (key - Qt.Key_F1 + 1);
        const special = {
            [Qt.Key_Return]: "return", [Qt.Key_Enter]: "enter", [Qt.Key_Escape]: "escape",
            [Qt.Key_Tab]: "tab", [Qt.Key_Backtab]: "tab", [Qt.Key_Space]: "space",
            [Qt.Key_Backspace]: "backspace", [Qt.Key_Delete]: "delete", [Qt.Key_Insert]: "ins",
            [Qt.Key_Left]: "left", [Qt.Key_Right]: "right", [Qt.Key_Up]: "up", [Qt.Key_Down]: "down",
            [Qt.Key_Home]: "home", [Qt.Key_End]: "end",
            [Qt.Key_CapsLock]: "capslock", [Qt.Key_NumLock]: "numlock",
            [Qt.Key_ScrollLock]: "scrolllock", [Qt.Key_Print]: "print",
            [Qt.Key_Pause]: "pause", [Qt.Key_Menu]: "menu",
            [Qt.Key_Minus]: "minus", [Qt.Key_Equal]: "equal",
            [Qt.Key_BracketLeft]: "bracketleft", [Qt.Key_BracketRight]: "bracketright",
            [Qt.Key_Semicolon]: "semicolon", [Qt.Key_Apostrophe]: "apostrophe",
            [Qt.Key_Comma]: "comma", [Qt.Key_Period]: "period", [Qt.Key_Slash]: "slash",
            [Qt.Key_Backslash]: "backslash", [Qt.Key_QuoteLeft]: "grave"
        };
        return special[key] ?? "";
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: Theme.pMedium
        anchors.rightMargin: Theme.pMedium
        spacing: Theme.sXSmall

        MatIcon {
            visible: !root.activeFocus
            anchors.verticalCenter: parent.verticalCenter
            text: "keyboard_command_key"
            size: 16
            color: Theme.outline
        }
        MatIcon {
            visible: root.activeFocus
            anchors.verticalCenter: parent.verticalCenter
            text: "keyboard"
            size: 16
            color: Theme.primary
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 40
            elide: Text.ElideRight
            text: root.hasCombo
                   ? [...root.mods, root.keyText].join(" + ")
                   : root.activeFocus ? "Press keys…"
                   : "Click, then press a combination"
            color: root.activeFocus && !root.hasCombo ? Theme.primary
                 : root.hasCombo ? Theme.onSurface
                 : Theme.outline
            font.family: root.hasCombo ? Theme.monoFamily : Theme.fontFamily
            font.pixelSize: Theme.fSmaller
        }
    }

    MouseArea {
        id: captureHover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.forceActiveFocus()
    }

    Keys.onPressed: event => {
        event.accepted = true;

        // update mod pills from whatever is pressed
        const mods = [];
        if (event.modifiers & Qt.MetaModifier) mods.push("SUPER");
        if (event.modifiers & Qt.ShiftModifier) mods.push("SHIFT");
        if (event.modifiers & Qt.ControlModifier) mods.push("CTRL");
        if (event.modifiers & Qt.AltModifier) mods.push("ALT");
        root.mods = mods;

        // escape: clear the combo, or let the dialog close when already empty
        if (event.key === Qt.Key_Escape) {
            if (root.hasCombo) {
                root.keyText = "";
                root.mods = [];
            } else {
                event.accepted = false;
            }
            return;
        }

        // pure modifier press: only refresh mods
        if (event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R
            || event.key === Qt.Key_Shift || event.key === Qt.Key_Control
            || event.key === Qt.Key_Alt || event.key === Qt.Key_AltGr
            || event.key === Qt.Key_Meta)
            return;

        const name = root.keyName(event.key);
        if (name !== "") {
            root.keyText = name;
            root.captured(root.mods.join("+"), name);
        }
    }
}
