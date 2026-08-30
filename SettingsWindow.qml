import QtQuick
import Quickshell
import QtQuick.Controls
import "."
import "pages"

Window {
    id: root

    width: 980
    height: 640
    minimumWidth: 860
    minimumHeight: 560
    visible: true
    title: "Caelestia Settings"
    color: Theme.bg

    onClosing: Qt.quit()

    Row {
        anchors.fill: parent

        // ---- sidebar (Nexus-style) -------------------------------------------
        Rectangle {
            width: 220
            height: parent.height
            color: Theme.surface

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Item {
                    width: parent.width
                    height: 48
                    Row {
                        anchors.centerIn: parent
                        spacing: 10
                        Rectangle {
                            width: 30; height: 30; radius: 9
                            color: Theme.primaryContainer
                            Text {
                                anchors.centerIn: parent
                                text: "C"; color: Theme.onPrimaryContainer
                                font.pixelSize: 16; font.bold: true
                            }
                        }
                        Text {
                            text: "Caelestia Settings"
                            color: Theme.onSurface
                            font.pixelSize: 14; font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Item { width: 1; height: 8 }

                Repeater {
                    model: [
                        { page: 0, icon: "home", label: "Overview" },
                        { page: 1, icon: "palette", label: "Appearance" },
                        { page: 2, icon: "dock_to_bottom", label: "Bar & Panels" },
                        { page: 3, icon: "bedtime", label: "Idle & Lock" },
                        { page: 4, icon: "keyboard_keys", label: "Keybinds" },
                        { page: 5, icon: "bolt", label: "Quick Actions" }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width
                        height: 40
                        radius: 12
                        color: swipe.currentIndex === modelData.page ? Theme.primaryContainer : "transparent"
                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            spacing: 12
                            Text {
                                text: modelData.label.charAt(0)
                                anchors.verticalCenter: parent.verticalCenter
                                color: swipe.currentIndex === modelData.page ? Theme.onPrimaryContainer : Theme.primary
                                font.pixelSize: 13; font.bold: true
                            }
                            Text {
                                text: modelData.label
                                anchors.verticalCenter: parent.verticalCenter
                                color: swipe.currentIndex === modelData.page ? Theme.onPrimaryContainer : Theme.onSurfaceVariant
                                font.pixelSize: 13
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: swipe.currentIndex = modelData.page
                        }
                    }
                }

                Item { width: 1; height: 12 }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: State.shellLoaded ? "shell.json loaded" : "loading…"
                    color: Theme.outline
                    font.pixelSize: 10
                }
            }
        }

        // ---- content -----------------------------------------------------------
        Rectangle {
            width: parent.width - 220
            height: parent.height
            color: Theme.bg

            SwipeView {
                id: swipe
                anchors.fill: parent
                interactive: false

                OverviewPage {}
                AppearancePage {}
                BarPage {}
                IdlePage {}
                KeybindsPage {}
                ActionsPage {}
            }
        }
    }

    // toast
    Rectangle {
        id: toast
        property bool show: false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: show ? 24 : -60
        width: toastText.implicitWidth + 40
        height: 38
        radius: 19
        color: Theme.primaryContainer
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 200 } }
        Text {
            id: toastText
            anchors.centerIn: parent
            color: Theme.onPrimaryContainer
            text: State.toastText ?? ""
            font.pixelSize: 12
        }
        Timer { id: hideT; interval: 2600; onTriggered: toast.show = false }
    }

    Connections {
        target: State
        function onToast(msg) {
            State.toastText = msg;
            toast.show = true;
            hideT.restart();
        }
    }
}
