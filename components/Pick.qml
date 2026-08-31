import QtQuick
import QtQuick.Controls
import ".."

// Caelestia-style dropdown.
Item {
    id: root

    property var model: []
    property string value: ""
    signal picked(string value)

    readonly property int currentIndex: model.indexOf(value)
    readonly property string label: currentIndex >= 0 ? model[currentIndex] : ""

    width: implicitWidth
    height: implicitHeight
    implicitWidth: 200
    implicitHeight: Theme.fSmaller + Theme.pSmall * 2 + 6

    Rectangle {
        anchors.fill: parent
        radius: Theme.rSmall
        color: Theme.layer(Theme.surfaceContainerHighest, 2)

        Behavior on color { ColorAnimation { duration: 200 } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.pMedium
            anchors.rightMargin: Theme.pSmall
            spacing: Theme.sXSmall

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - icon.width - parent.spacing
                text: root.label
                font.pixelSize: Theme.fSmaller
                elide: Text.ElideRight
            }
            MatIcon {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                text: popup.visible ? "expand_less" : "expand_more"
                size: 18
                color: Theme.onSurfaceVariant
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: popup.visible ? popup.close() : popup.open()
        }
    }

    Popup {
        id: popup

        x: 0
        y: root.height + Theme.sXSmall
        width: root.width
        height: Math.min(list.contentHeight + Theme.pSmall * 2, 300)
        padding: Theme.pXSmall
        closePolicy: Popup.CloseOnPressOutside | Popup.CloseOnEscape

        background: Rectangle {
            radius: Theme.rMedium
            color: Theme.surfaceContainer
            border.width: 1
            border.color: Theme.outlineVariant
        }

        contentItem: ListView {
            id: list
            clip: true
            model: root.model
            spacing: 2

            delegate: Rectangle {
                id: item
                required property string modelData
                width: list.width
                height: Theme.fSmaller + Theme.pMedium
                radius: Theme.rXSmall
                color: modelData === root.value
                       ? Theme.secondaryContainer
                       : hover.hovered ? Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, 0.08)
                       : "transparent"

                HoverHandler { id: hover }

                StyledText {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.pMedium
                    text: item.modelData
                    font.pixelSize: Theme.fSmaller
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    color: item.modelData === root.value ? Theme.onSecondaryContainer : Theme.onSurface
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.value = item.modelData;
                        root.picked(item.modelData);
                        popup.close();
                    }
                }
            }
        }
    }
}
