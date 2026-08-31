import QtQuick
import ".."

// Caelestia button: pill-shaped (radius morphs to smaller when pressed),
// M3 filled / tonal / text variants.
Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property int style: 0          // 0 filled, 1 tonal, 2 text
    signal clicked

    readonly property bool filled: style === 0
    readonly property bool tonal: style === 1

    width: implicitWidth
    height: implicitHeight
    implicitWidth: content.implicitWidth + Theme.pLarge * 2
    implicitHeight: Theme.fSmaller + Theme.pLargeInc + 6

    radius: ma.pressed ? Theme.rMedium : implicitHeight / 2
    color: filled ? (ma.pressed ? Theme.primaryDim : Theme.primary)
         : tonal ? Theme.secondaryContainer
         : ma.pressed ? Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, 0.12)
         : "transparent"

    Behavior on radius { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 120 } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Theme.sXSmall

        MatIcon {
            visible: root.icon !== ""
            text: root.icon
            size: 18
            fill: 1
            anchors.verticalCenter: parent.verticalCenter
            color: root.filled ? Theme.onPrimary
                 : root.tonal ? Theme.onSecondaryContainer
                 : Theme.primary
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            font.pixelSize: Theme.fSmaller
            font.weight: Font.Medium
            color: root.filled ? Theme.onPrimary
                 : root.tonal ? Theme.onSecondaryContainer
                 : Theme.primary
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
