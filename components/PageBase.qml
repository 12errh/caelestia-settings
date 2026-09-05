import QtQuick
import ".."

// Caelestia Nexus PageBase pattern: title, scrollable content, capped width.
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    default property alias content: contentCol.data
    property alias overlay: overlaySlot.data
    property alias flick: flick

    readonly property int cappedWidth: Math.min(800, width)

    implicitWidth: parent ? parent.width : 0
    implicitHeight: parent ? parent.height : 0

    // popups/dialogs declared via `overlay:` parent here, above the flickable
    Item {
        id: overlaySlot
        anchors.fill: parent
        z: 100
    }

    Column {
        id: header
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cappedWidth
        topPadding: Theme.pXLarge
        spacing: Theme.sXSmall

        StyledText {
            width: parent.width
            text: root.title
            font.pixelSize: Theme.fXLarge
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
        StyledText {
            visible: root.subtitle !== ""
            width: parent.width
            text: root.subtitle
            color: Theme.onSurfaceVariant
            font.pixelSize: Theme.fSmaller
            elide: Text.ElideRight
        }
    }

    Flickable {
        id: flick
        anchors.top: header.bottom
        anchors.topMargin: Theme.pMedium
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cappedWidth
        bottomMargin: Theme.pXLarge
        contentWidth: width
        contentHeight: contentCol.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: contentCol
            width: parent.width
            spacing: Theme.sSmall
        }
    }

    StyledScrollBar {
        flick: flick
    }
}
