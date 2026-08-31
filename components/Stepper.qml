import QtQuick
import ".."

// Caelestia StepperRow control: editable value + minus/plus buttons.
Item {
    id: root

    property real from: 0
    property real to: 100
    property real stepSize: 1
    property real value: 0
    property string suffix: ""
    signal modified(real value)

    readonly property int digits: stepSize < 1 ? 2 : 0

    width: implicitWidth
    height: implicitHeight
    implicitWidth: box.width
    implicitHeight: box.height

    function clamp(v) {
        return Math.max(from, Math.min(to, v));
    }

    Rectangle {
        id: box
        width: 160
        height: Theme.fSmaller + Theme.pSmall * 2 + 6
        radius: Theme.rSmall
        color: Theme.layer(Theme.surfaceContainerHighest, 2)

        Behavior on color { ColorAnimation { duration: 200 } }

        Row {
            anchors.centerIn: parent
            spacing: Theme.sXSmall

            Rectangle {
                width: 26; height: 26
                radius: Theme.rXSmall
                anchors.verticalCenter: parent.verticalCenter
                color: minusMa.pressed ? Theme.surfaceVariant : "transparent"
                MatIcon {
                    anchors.centerIn: parent
                    text: "remove"; size: 16; fill: 1; color: Theme.onSurfaceVariant
                }
                MouseArea {
                    id: minusMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.value = root.clamp(Math.round((root.value - root.stepSize) / root.stepSize) * root.stepSize);
                        root.modified(root.value);
                    }
                }
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.value.toFixed(root.digits) + root.suffix
                font.pixelSize: Theme.fSmaller
                font.family: Theme.monoFamily
                color: Theme.onSurface
            }

            Rectangle {
                width: 26; height: 26
                radius: Theme.rXSmall
                anchors.verticalCenter: parent.verticalCenter
                color: plusMa.pressed ? Theme.surfaceVariant : "transparent"
                MatIcon {
                    anchors.centerIn: parent
                    text: "add"; size: 16; fill: 1; color: Theme.onSurfaceVariant
                }
                MouseArea {
                    id: plusMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.value = root.clamp(Math.round((root.value + root.stepSize) / root.stepSize) * root.stepSize);
                        root.modified(root.value);
                    }
                }
            }
        }
    }
}
