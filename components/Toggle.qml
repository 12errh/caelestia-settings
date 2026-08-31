import QtQuick
import ".."

// Caelestia StyledSwitch: compact M3 switch.
// Track height ~ body font + padding, thumb stretches while pressed.
Item {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    readonly property int trackH: Theme.fSmaller + Theme.pSmall * 2 + 6 // ~30
    readonly property real thumbW: root.pressed ? trackH * 1.2 : trackH - Theme.pXSmall
    readonly property bool pressed: ma.pressed

    width: implicitWidth
    height: implicitHeight
    implicitWidth: Math.round(trackH * 1.7)
    implicitHeight: trackH

    Rectangle {
        anchors.fill: parent
        radius: Theme.rXXLarge
        color: root.checked ? Theme.primary : Theme.surfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: Theme.outline

        Behavior on color { ColorAnimation { duration: 200 } }

        Rectangle {
            id: thumb
            y: Theme.pXSmall / 2
            x: root.checked ? parent.width - root.thumbW - Theme.pXSmall / 2 : Theme.pXSmall / 2
            width: root.thumbW
            height: parent.height - Theme.pXSmall
            radius: Theme.rXXLarge
            color: root.checked ? Theme.onPrimary : Theme.outline

            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.checked = !root.checked;
            root.toggled(root.checked);
        }
    }
}
