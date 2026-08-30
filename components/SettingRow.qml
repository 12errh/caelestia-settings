import QtQuick
import ".."

// Nexus-style row: title + optional description on the left, control on the right.
Item {
    id: root

    default property alias control: slot.data
    property string label: ""
    property string desc: ""

    width: parent ? parent.width : 0
    height: Math.max(46, labelCol.implicitHeight + 14)

    Column {
        id: labelCol
        anchors.left: parent.left
        anchors.right: slot.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 6
        anchors.rightMargin: 12
        spacing: 2

        Text { text: root.label; color: Theme.onSurface; font.pixelSize: 13 }
        Text {
            visible: root.desc !== ""
            text: root.desc; color: Theme.onSurfaceVariant
            font.pixelSize: 11; wrapMode: Text.Wrap; width: parent.width
        }
    }

    Item {
        id: slot
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.surfaceHighest
        opacity: 0.5
    }
}
