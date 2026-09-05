import QtQuick
import ".."

// Page inside the floating sheet.
// - Big "hero" header (icon chip + large title) at the top of the scroll.
// - Scrolling fades the hero out while a slim sticky title bar fades in at the
//   very top of the sheet (Apple-style collapsing header), with bouncy
//   overscroll on the Flickable.
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property string icon: ""            // material glyph shown next to the title
    default property alias content: contentCol.data
    property alias overlay: overlaySlot.data
    property alias flick: flick

    // how far content is inset from the sheet's rounded edge
    readonly property int pad: Theme.pLargeInc
    readonly property int topPad: Theme.pLargeInc + Theme.pXSmall

    // popups/dialogs declared via `overlay:` live above the scroll + mini bar
    Item {
        id: overlaySlot
        anchors.fill: parent
        z: 100
    }

    // ---- sticky mini title bar (fades in once you scroll) --------------------
    Rectangle {
        id: miniBar

        width: parent.width
        height: Theme.fLarger + Theme.pLarge + 8
        z: 50
        color: Theme.surfacePanel()

        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Theme.rMedium
        bottomRightRadius: Theme.rMedium

        readonly property real prog: Math.max(0, Math.min(1, (flick.contentY - 24) / 56))

        opacity: miniBar.prog

        // hairline under the bar
        Rectangle {
            width: parent.width
            height: 1
            y: parent.height - 1
            color: Theme.outlineVariant
            opacity: miniBar.prog * 0.8
        }

        Row {
            width: parent.width - root.pad * 2
            height: parent.height
            anchors.left: parent.left
            anchors.leftMargin: root.pad
            spacing: Theme.sSmall

            MatIcon {
                visible: root.icon !== ""
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                size: 18
                fill: 1
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: Theme.primary
            }

            StyledText {
                width: parent.width - (root.icon !== "" ? 18 + parent.spacing : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                elide: Text.ElideRight
                font.pixelSize: Theme.fLarger
                font.weight: Font.Medium
            }
        }
    }

    // ---- scrollable content -----------------------------------------------------
    Flickable {
        id: flick
        anchors.fill: parent
        clip: true
        boundsBehavior: Flickable.DragAndOvershootBounds
        flickDeceleration: 1500
        maximumFlickVelocity: 5000

        contentWidth: width
        contentHeight: Math.max(body.y + body.implicitHeight + Theme.pXLarge, height)
        bottomMargin: Theme.pLarge

        Column {
            id: body
            x: root.pad
            y: root.topPad
            width: flick.width - root.pad * 2
            spacing: Theme.sLarge

            // ---- hero header (fades + compresses as it scrolls back) ----
            Row {
                id: heroRow

                // 0 at the very top -> 1 once the title has scrolled away
                readonly property real prog: Math.max(0, Math.min(1, flick.contentY / 72))

                width: parent.width
                opacity: 1 - heroRow.prog
                scale: Math.max(0.84, 1 - heroRow.prog * 0.16)
                transformOrigin: Item.Bottom
                spacing: Theme.sMedium

                // tonal icon chip echoes the dock's round buttons
                Rectangle {
                    id: chip
                    width: 52
                    height: 52
                    radius: Theme.rMedium
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.primaryContainer

                    MatIcon {
                        anchors.fill: parent
                        anchors.margins: 13
                        text: root.icon
                        size: 26
                        fill: 1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: Theme.onPrimaryContainer
                    }
                }

                Column {
                    width: parent.width - chip.width - parent.spacing
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.sXSmall

                    StyledText {
                        width: parent.width
                        text: root.title
                        font.pixelSize: Theme.fHero
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    StyledText {
                        visible: root.subtitle !== ""
                        width: parent.width
                        text: root.subtitle
                        color: Theme.onSurfaceVariant
                        font.pixelSize: Theme.fSmaller
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Column {
                id: contentCol
                width: parent.width
                spacing: Theme.sMedium
            }
        }
    }

    StyledScrollBar {
        flick: flick
    }
}
