import QtQuick
import ".."

// Caelestia StyledTextField equivalent: filled M3 field.
Rectangle {
    id: root

    property string placeholder: ""
    property alias text: input.text
    signal accepted(string text)

    width: implicitWidth
    height: implicitHeight
    implicitWidth: 220
    implicitHeight: Theme.fSmaller + Theme.pMedium * 2 + 6
    radius: Theme.rSmall
    color: Theme.layer(Theme.surfaceContainerHighest, 2)
    border.width: input.activeFocus ? 2 : 0
    border.color: Theme.primary

    Behavior on border.width { NumberAnimation { duration: 100 } }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: Theme.pMedium
        anchors.rightMargin: Theme.pMedium
        verticalAlignment: TextInput.AlignVCenter
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fSmaller
        color: Theme.onSurface
        selectionColor: Theme.primaryContainer
        selectedTextColor: Theme.onPrimaryContainer
        clip: true

        Text {
            visible: !input.text && !input.activeFocus
            text: root.placeholder
            color: Theme.outline
            font: input.font
            verticalAlignment: Text.AlignVCenter
            anchors.fill: parent
        }

        onAccepted: root.accepted(input.text)
    }
}
