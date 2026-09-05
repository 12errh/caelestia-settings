import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "."
import "components"
import "pages"

FloatingWindow {
    id: root

    implicitWidth: 1000
    implicitHeight: 660
    minimumSize: Qt.size(820, 540)
    title: "Caelestia Settings"
    color: Theme.layer(Theme.background, 0)
    visible: true

    Component.onDestruction: Store.flush()

    // Hyprland has no minimize: hide to a special workspace instead.
    // Restore with: hyprctl dispatch togglespecialworkspace caelestia-settings
    function minimizeWindow() {
        const proc = Qt.createQmlObject("import Quickshell.Io; Process { command: ['hyprctl', 'dispatch', 'movetoworkspacesilent', 'special:caelestia-settings'] }", root);
        proc.running = true;
        Store.toast("Hidden — restore: hyprctl dispatch togglespecialworkspace caelestia-settings");
    }

    // IPC: control the window from the CLI
    // e.g. qs -c caelestia-settings ipc call window maximize
    IpcHandler {
        target: "window"

        function maximize(): void { root.maximized = !root.maximized; }
        function close(): void { Qt.quit(); }
        function toast(msg: string): void { Store.toast(msg); }
    }

    // IPC: read/write shell.json values from the CLI
    // e.g. qs -c caelestia-settings ipc call config get bar.persistent
    IpcHandler {
        target: "config"

        function get(path: string): string { return JSON.stringify(Store.getCfg(path, null)); }
        function set(path: string, value: string): void {
            let v;
            try { v = JSON.parse(value); } catch (e) { v = value; }
            Store.setCfg(path, v);
        }
    }

    // ---- window chrome --------------------------------------------------------
    Rectangle {
        id: chrome
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 48
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: windowButtons.width + Theme.sMedium
            onPressed: root.startSystemMove()
            onDoubleClicked: root.maximized = !root.maximized
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Theme.pLargeInc
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.sSmall

            Rectangle {
                width: 28
                height: 28
                radius: width / 2
                color: Theme.primaryContainer
                anchors.verticalCenter: parent.verticalCenter

                MatIcon {
                    anchors.fill: parent
                    anchors.margins: 5
                    text: "settings"
                    size: 16
                    fill: 1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: Theme.onPrimaryContainer
                }
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: "Caelestia Settings"
                font.pixelSize: Theme.fNormal
                font.weight: Font.Medium
            }
        }

        Row {
            id: windowButtons
            anchors.right: parent.right
            anchors.rightMargin: Theme.sSmall
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.sXSmall

            WindowCtrlButton {
                icon: "remove"
                onClicked: root.minimizeWindow()
            }
            WindowCtrlButton {
                icon: root.maximized ? "filter_none" : "crop_square"
                onClicked: root.maximized = !root.maximized
            }
            WindowCtrlButton {
                icon: "close"
                hoverColor: Theme.error
                onClickColor: Theme.onError
                onClicked: Qt.quit()
            }
        }
    }

    component WindowCtrlButton: Item {
        id: wcb

        property string icon: ""
        property color hoverColor: Theme.onSurface
        property color onClickColor: Theme.onSurface
        signal clicked

        width: 32
        height: 32

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: hover.hovered
                   ? Qt.rgba(wcb.hoverColor.r, wcb.hoverColor.g, wcb.hoverColor.b, 0.15)
                   : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        MatIcon {
            anchors.fill: parent
            anchors.margins: 7
            text: wcb.icon
            size: 18
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: hover.hovered ? wcb.onClickColor : Theme.onSurfaceVariant
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        HoverHandler { id: hover }
        TapHandler { onTapped: wcb.clicked() }
    }

    // ---- body: nav + content ---------------------------------------------------
    Row {
        anchors.top: chrome.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        // nav pane (Nexus NavLocations style)
        Rectangle {
            width: 260
            height: parent.height
            color: "transparent"

            Column {
                id: navCol
                anchors.fill: parent
                anchors.margins: Theme.pMedium
                spacing: Theme.sSmall

                Repeater {
                    id: navList

                    model: [
                        { page: 0, icon: "home", label: "Overview", desc: "System & versions" },
                        { page: 1, icon: "palette", label: "Appearance", desc: "Transparency, scales, fonts" },
                        { page: 2, icon: "dock_to_bottom", label: "Bar & Panels", desc: "Bar entries and icons" },
                        { page: 3, icon: "bedtime", label: "Idle & Lock", desc: "Timeouts and inhibition" },
                        { page: 4, icon: "keyboard_keys", label: "Keybinds", desc: "Hyprland bindings" },
                        { page: 5, icon: "bolt", label: "Quick Actions", desc: "Theme and services" }
                    ]

                    delegate: Rectangle {
                        id: navItem

                        required property var modelData
                        required property int index
                        readonly property bool isCurrent: pages.currentIndex === index

                        width: navCol.width
                        height: layout.implicitHeight + Theme.pLargeInc
                        radius: Theme.rLarge

                        color: isCurrent
                               ? Theme.secondaryContainer
                               : hover.hovered ? Theme.layer(Theme.surfaceContainerHigh, 2) : "transparent"

                        Behavior on color { ColorAnimation { duration: 200 } }

                        StateLayer {
                            tint: navItem.isCurrent ? Theme.onSecondaryContainer : Theme.onSurface
                            topLeftRadiusOverride: Theme.rLarge
                            topRightRadiusOverride: Theme.rLarge
                            bottomLeftRadiusOverride: Theme.rLarge
                            bottomRightRadiusOverride: Theme.rLarge
                        }

                        Row {
                            id: layout
                            anchors.fill: parent
                            anchors.margins: Theme.pMedium
                            spacing: Theme.sMedium

                            Rectangle {
                                id: iconCircle
                                width: height
                                height: Theme.fLarger + Theme.pSmall
                                radius: width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: navItem.isCurrent ? Theme.primary : Theme.secondaryContainer

                                MatIcon {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    text: navItem.modelData.icon
                                    size: 18
                                    fill: 1
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: navItem.isCurrent ? Theme.onPrimary : Theme.onSecondaryContainer
                                }
                            }

                            Column {
                                width: parent.width - iconCircle.width - parent.spacing
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.sXSmall

                                StyledText {
                                    width: parent.width
                                    text: navItem.modelData.label
                                    font.pixelSize: Theme.fSmaller
                                    font.weight: navItem.isCurrent ? Font.Medium : Font.Normal
                                    elide: Text.ElideRight
                                    color: navItem.isCurrent ? Theme.onSecondaryContainer : Theme.onSurface
                                }
                                StyledText {
                                    width: parent.width
                                    text: navItem.modelData.desc
                                    color: Theme.onSurfaceVariant
                                    font.pixelSize: Theme.fSmall
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        HoverHandler { id: hover }
                        TapHandler { onTapped: pages.currentIndex = navItem.index }
                    }
                }

                Item { width: 1; height: Theme.pSmall }

                StyledText {
                    visible: false // reserved
                    text: Store.shellLoaded ? "shell.json loaded" : "loading…"
                    color: Theme.outline
                    font.pixelSize: Theme.fSmall
                }
            }
        }

        // vertical divider
        Rectangle {
            width: 1
            height: parent.height
            color: Theme.outlineVariant
            opacity: 0.6
        }

        // content
        Rectangle {
            width: parent.width - 260 - 1
            height: parent.height
            color: "transparent"

            StackLayout {
                id: pages
                anchors.fill: parent
                currentIndex: 0

                OverviewPage {}
                AppearancePage {}
                BarPage {}
                IdlePage {}
                KeybindsPage {}
                ActionsPage {}
            }
        }
    }

    // ---- edge resize handles ----------------------------------------------------
    component ResizeEdge: MouseArea {
        property int edges: 0
        z: 10
        hoverEnabled: true
        cursorShape: {
            const horiz = edges & (Qt.LeftEdge | Qt.RightEdge);
            const vert = edges & (Qt.TopEdge | Qt.BottomEdge);
            if (horiz && vert)
                return (edges === (Qt.TopEdge | Qt.LeftEdge) || edges === (Qt.BottomEdge | Qt.RightEdge))
                       ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor;
            return horiz ? Qt.SizeHorCursor : Qt.SizeVerCursor;
        }
        onPressed: root.startSystemResize(edges)
    }

    ResizeEdge { edges: Qt.TopEdge; x: 8; y: 0; width: parent.width - 16; height: 6 }
    ResizeEdge { edges: Qt.BottomEdge; x: 8; y: parent.height - 6; width: parent.width - 16; height: 6 }
    ResizeEdge { edges: Qt.LeftEdge; x: 0; y: 8; width: 6; height: parent.height - 16 }
    ResizeEdge { edges: Qt.RightEdge; x: parent.width - 6; y: 8; width: 6; height: parent.height - 16 }
    ResizeEdge { edges: Qt.TopEdge | Qt.LeftEdge; x: 0; y: 0; width: 12; height: 12 }
    ResizeEdge { edges: Qt.TopEdge | Qt.RightEdge; x: parent.width - 12; y: 0; width: 12; height: 12 }
    ResizeEdge { edges: Qt.BottomEdge | Qt.LeftEdge; x: 0; y: parent.height - 12; width: 12; height: 12 }
    ResizeEdge { edges: Qt.BottomEdge | Qt.RightEdge; x: parent.width - 12; y: parent.height - 12; width: 12; height: 12 }

    // ---- toast --------------------------------------------------------------------
    Rectangle {
        id: toast

        property bool show: false

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: show ? Theme.pLargeInc : -height - 8
        width: toastText.implicitWidth + Theme.pXLarge
        height: toastText.implicitHeight + Theme.pMedium
        radius: Theme.rMedium
        color: Theme.layer(Theme.surfaceContainerHighest, 2)
        border.width: 1
        border.color: Theme.outlineVariant

        Behavior on anchors.bottomMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 200 } }

        StyledText {
            id: toastText
            anchors.centerIn: parent
            text: Store.toastText ?? ""
            font.pixelSize: Theme.fSmaller
        }

        Timer { id: hideT; interval: 2600; onTriggered: toast.show = false }
    }

    Connections {
        target: Store

        function onToast(msg) {
            Store.toastText = msg;
            toast.show = true;
            hideT.restart();
        }
    }
}
