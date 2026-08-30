import QtQuick
import ".."

Rectangle {
    default property alias content: inner.data
    property string title: ""

    width: parent ? parent.width : 0
    height: inner.implicitHeight + (title ? 52 : 28)
    radius: 18
    color: Theme.surface

    Text {
        visible: title !== ""
        text: title
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 16
        color: Theme.primary
        font.pixelSize: 13
        font.bold: true
    }

    Column {
        id: inner
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 14
        anchors.topMargin: title ? 44 : 14
        spacing: 2
    }
}
