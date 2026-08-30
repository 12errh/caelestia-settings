import QtQuick
import QtQuick.Controls
import ".."

Switch {
    id: t
    indicator: Rectangle {
        implicitWidth: 42
        implicitHeight: 24
        radius: 12
        color: t.checked ? Theme.primary : Theme.surfaceHighest
        Behavior on color { ColorAnimation { duration: 150 } }
        Rectangle {
            x: t.checked ? parent.width - width - 3 : 3
            anchors.verticalCenter: parent.verticalCenter
            width: 18; height: 18; radius: 9
            color: t.checked ? Theme.onPrimary : Theme.onSurfaceVariant
            Behavior on x { NumberAnimation { duration: 150 } }
        }
    }
}
