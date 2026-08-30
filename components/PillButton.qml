import QtQuick
import QtQuick.Controls
import ".."

Button {
    id: b
    implicitHeight: 36
    background: Rectangle {
        radius: 18
        color: b.pressed ? Theme.primaryContainer : (b.highlighted ? Theme.primary : Theme.surfaceHighest)
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    contentItem: Text {
        text: b.text
        color: b.highlighted ? Theme.onPrimary : Theme.onSurface
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
