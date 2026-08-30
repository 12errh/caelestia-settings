import QtQuick
import QtQuick.Controls
import ".."

SpinBox {
    id: box
    editable: true
    background: Rectangle {
        radius: 12
        color: Theme.surfaceHighest
        border.width: 1
        border.color: Theme.outline
    }
    contentItem: TextInput {
        text: box.textFromValue(box.value, box.locale)
        font.family: Theme.fontFamily
        font.pixelSize: 12
        color: Theme.onSurface
        selectionColor: Theme.primary
        selectedTextColor: Theme.onPrimary
        readOnly: !box.editable
        validator: box.validator
        inputMethodHints: Qt.ImhFormattedNumbersOnly
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 56
        verticalAlignment: TextInput.AlignVCenter
    }
    up.indicator: Rectangle {
        x: box.mirrored ? 0 : box.width - width
        height: box.height
        width: 28
        radius: 10
        color: box.up.pressed ? Theme.primary : Theme.surfaceHigh
        Text { text: "+"; anchors.centerIn: parent; color: Theme.onSurface; font.pixelSize: 13 }
    }
    down.indicator: Rectangle {
        x: box.mirrored ? box.width - width : 0
        height: box.height
        width: 28
        radius: 10
        color: box.down.pressed ? Theme.primary : Theme.surfaceHigh
        Text { text: "−"; anchors.centerIn: parent; color: Theme.onSurface; font.pixelSize: 13 }
    }
}
