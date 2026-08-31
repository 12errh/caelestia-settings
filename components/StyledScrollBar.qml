import QtQuick
import ".."

// Minimal M3 scrollbar: thin, translucent, tracks a Flickable's geometry.
Item {
    property Flickable flick: null

    x: flick ? flick.x + flick.width - width : 0
    y: flick ? flick.y : 0
    height: flick ? flick.height : 0
    width: 6

    Rectangle {
        x: 2
        width: 2
        radius: 1
        color: Theme.onSurfaceVariant
        opacity: flick && flick.moving ? 0.7 : 0

        readonly property real contentRatio: flick && flick.contentHeight > flick.height
                                            ? flick.height / flick.contentHeight : 1

        y: flick ? flick.visibleArea.yPosition * flick.height + 2 : 0
        height: Math.max(20, (flick ? flick.height : 0) * contentRatio - 4)

        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
}
