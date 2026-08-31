import QtQuick
import ".."

// Caelestia settings row: grouped rounded background, state layer,
// label + subtext on the left, a control slot on the right.
Rectangle {
    id: root

    property string label: ""
    property string subtext: ""
    property bool first: false
    property bool last: false
    default property alias control: slot.data

    topLeftRadius: first ? Theme.rLarge : Theme.rXSmall
    topRightRadius: first ? Theme.rLarge : Theme.rXSmall
    bottomLeftRadius: last ? Theme.rLarge : Theme.rXSmall
    bottomRightRadius: last ? Theme.rLarge : Theme.rXSmall

    color: Theme.layer(Theme.surfaceContainerHigh, 2)

    Behavior on color { ColorAnimation { duration: 200 } }

    width: parent ? parent.width : 0
    height: Math.max(60, col.implicitHeight + Theme.pLarge)

    StateLayer {
        tint: Theme.onSurface
        topLeftRadiusOverride: root.topLeftRadius
        topRightRadiusOverride: root.topRightRadius
        bottomLeftRadiusOverride: root.bottomLeftRadius
        bottomRightRadiusOverride: root.bottomRightRadius
    }

    Row {
        id: row
        anchors.fill: parent
        anchors.leftMargin: Theme.pLargeInc
        anchors.rightMargin: Theme.pLargeInc
        spacing: Theme.sMedium

        Column {
            id: col
            width: parent.width - slot.width - parent.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.sXSmall

            StyledText {
                width: parent.width
                text: root.label
                font.pixelSize: Theme.fSmaller
                elide: Text.ElideRight
            }
            StyledText {
                width: parent.width
                visible: root.subtext !== ""
                text: root.subtext
                color: Theme.outline
                font.pixelSize: Theme.fSmall
                elide: Text.ElideRight
                wrapMode: Text.WordWrap
            }
        }

        Item {
            id: slot
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width
            height: childrenRect.height
        }
    }
}
