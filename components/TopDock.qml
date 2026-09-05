import QtQuick
import ".."

// Clean floating dock: equal round icon buttons inside a glass capsule.
// The active page gets a filled tonal button that glides smoothly from one
// icon to the next; hovering just tints the icon underneath.
Item {
    id: root

    property var entries: []            // [{ icon, label }]
    property int currentIndex: 0
    signal activate(int index)

    readonly property real iconSize: 44
    readonly property real iconSpacing: 10
    readonly property real capsulePad: 14
    readonly property int count: root.entries.length

    readonly property real capsuleWidth: root.count * root.iconSize + (root.count - 1) * root.iconSpacing + root.capsulePad * 2
    readonly property real capsuleHeight: root.iconSize + root.capsulePad * 2

    width: root.capsuleWidth
    height: root.capsuleHeight

    // ---- glass capsule -------------------------------------------------------
    Rectangle {
        id: capsule
        anchors.fill: parent
        radius: parent.height / 2
        color: Theme.layer(Theme.surfaceContainerHighest, 2)
        border.width: 1
        border.color: Theme.outlineVariant

        Behavior on color { ColorAnimation { duration: 200 } }
    }

    // thin highlight across the top so it reads as glass, not a flat bar
    Rectangle {
        width: parent.width - 4
        height: (parent.height - 4) / 2
        x: 2
        y: 2
        radius: height
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.1) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // ---- icons + sliding indicator --------------------------------------------
    Item {
        anchors.fill: parent
        anchors.leftMargin: root.capsulePad
        anchors.rightMargin: root.capsulePad
        anchors.topMargin: root.capsulePad
        anchors.bottomMargin: root.capsulePad

        // filled button that glides to the active icon
        Rectangle {
            id: indicator
            width: root.iconSize
            height: root.iconSize
            radius: Theme.rMedium
            color: Theme.primary

            x: Math.max(0, root.currentIndex) * (root.iconSize + root.iconSpacing)
            Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 200 } }
        }

        Row {
            anchors.fill: parent
            spacing: root.iconSpacing

            Repeater {
                model: root.entries

                delegate: Item {
                    id: dg
                    required property var modelData
                    required property int index

                    readonly property bool active: root.currentIndex === dg.index

                    width: root.iconSize
                    height: root.iconSize

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.rMedium
                        color: hovered.hovered && !dg.active
                               ? Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, 0.1)
                               : "transparent"

                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    MatIcon {
                        anchors.fill: parent
                        anchors.margins: 11
                        text: dg.modelData.icon
                        size: 24
                        fill: 1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: dg.active ? Theme.onPrimary
                             : hovered.hovered ? Theme.onSurface
                             : Theme.onSurfaceVariant

                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    HoverHandler { id: hovered }
                    TapHandler { onTapped: root.activate(dg.index) }
                }
            }
        }
    }
}
