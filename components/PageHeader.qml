import QtQuick
import ".."
import "../components"

Rectangle {
    width: parent ? parent.width : 0
    height: header.implicitHeight + 24
    color: "transparent"

    property string title: ""
    property string subtitle: ""

    Column {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        spacing: 2
        Text { text: title; color: Theme.onSurface; font.pixelSize: 20; font.bold: true }
        Text { visible: subtitle !== ""; text: subtitle; color: Theme.onSurfaceVariant; font.pixelSize: 12 }
    }
}
