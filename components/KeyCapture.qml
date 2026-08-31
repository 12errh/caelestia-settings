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

    readonly property var modNames: ({
        [Qt.MetaModifier]: "SUPER",
        [Qt.ShiftModifier]: "SHIFT",
        [Qt.ControlModifier]: "CTRL",
        [Qt.AltModifier]: "ALT"
    })

    function keyName(key, text): string {
        const special = {
            [Qt.Key_Return]: "return", [Qt.Key_Enter]: "enter", [Qt.Key_Escape]: "escape",
            [Qt.Key_Tab]: "tab", [Qt.Key_Backtab]: "tab", [Qt.Key_Space]: "space",
            [Qt.Key_Backspace]: "backspace", [Qt.Key_Delete]: "delete", [Qt.Key_Insert]: "ins",
            [Qt.Key_Left]: "left", [Qt.Key_Right]: "right", [Qt.Key_Up]: "up", [Qt.Key_Down]: "down",
            [Qt.Key_Home]: "home", [Qt.Key_End]: "end",
            [Qt.Key_PageUp]: "pageup", [Qt.Key_PageDown]: "pagedown",
            [Qt.Key_CapsLock]: "capslock", [Qt.Key_NumLock]: "numlock",
            [Qt.Key_ScrollLock]: "scrolllock", [Qt.Key_Print]: "print",
            [Qt.Key_Pause]: "pause", [Qt.Key_Menu]: "menu",
            [Qt.Key_Minus]: "minus", [Qt.Key_Equal]: "equal",
            [Qt.Key_BracketLeft]: "bracketleft", [Qt.Key_BracketRight]: "bracketright",
            [Qt.Key_Semicolon]: "semicolon", [Qt.Key_Apostrophe]: "apostrophe",
            [Qt.Key_Comma]: "comma", [Qt.Key_Period]: "period", [Qt.Key_Slash]: "slash",
            [Qt.Key_Backslash]: "backslash", [Qt.Key_QuoteLeft]: "grave"
        };
        if (special[key] !== undefined)
            return special[key];
        if (key >= Qt.Key_F1 && key <= Qt.Key_F35)
            return "F" + (key - Qt.Key_F1 + 1);
        if (text && text.trim().length > 0)
            return text.toUpperCase();
        return "";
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
            text: root.activeFocus
                   ? "Press keys…"
                   : (root.mods.length + (root.keyText ? 1 : 0)) > 0
                     ? [...root.mods, root.keyText].join(" + ")
                     : "Click, then press a combination"
            color: root.activeFocus ? Theme.primary
                 : (root.mods.length + (root.keyText ? 1 : 0)) > 0 ? Theme.onSurface
                 : Theme.outline
            font.family: (root.mods.length + (root.keyText ? 1 : 0)) > 0 ? Theme.monoFamily : Theme.fontFamily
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

        // pure modifier press: only refresh mods
        if (event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R
            || event.key === Qt.Key_Shift || event.key === Qt.Key_Control
            || event.key === Qt.Key_Alt || event.key === Qt.Key_AltGr
            || event.key === Qt.Key_Meta)
            return;

        const name = root.keyName(event.key, event.text);
        if (name !== "")
            root.keyText = name;
    }

    Keys.onEscapePressed: event => {
        event.accepted = true;
        root.keyText = "";
        root.mods = [];
        root.focus = false;
    }
}
