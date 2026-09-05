import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import "."
import "components"
import "pages"

FloatingWindow {
    id: root

    implicitWidth: 1040
    implicitHeight: 700
    minimumSize: Qt.size(860, 560)
    title: "Caelestia Settings"
    color: Theme.layer(Theme.background, 0)
    visible: true

    // pages shown by the dock, in order
    property var dockEntries: [
        { icon: "home", label: "Overview", page: 0 },
        { icon: "palette", label: "Appearance", page: 1 },
        { icon: "dock_to_bottom", label: "Bar & Panels", page: 2 },
        { icon: "bedtime", label: "Idle & Lock", page: 3 },
        { icon: "keyboard_keys", label: "Keybinds", page: 4 },
        { icon: "bolt", label: "Quick Actions", page: 5 }
    ]

    property int current: 0

    property var pagesList: []

    Component.onCompleted: {
        pagesList = [overview, appearance, barPage, idlePage, keybinds, actions];
    }

    Component.onDestruction: Store.flush()

    // Hyprland has no minimize: hide to a special workspace instead.
    // Restore with: hyprctl dispatch togglespecialworkspace caelestia-settings
    function minimizeWindow() {
        const proc = Qt.createQmlObject("import Quickshell.Io; Process { command: ['hyprctl', 'dispatch', 'movetoworkspacesilent', 'special:caelestia-settings'] }", root);
        proc.running = true;
        Store.toast("Hidden — restore: hyprctl dispatch togglespecialworkspace caelestia-settings");
    }

    // ---- switch pages with a clean crossfade (no stacked/ghost pages) ----------
    function navTo(i) {
        if (i < 0 || i >= root.pagesList.length)
            return;
        if (i === root.current)
            return;

        const list = root.pagesList;
        const inn = list[i];
        root.current = i;

        // hide everything first so pages can never pile on top of each other
        for (let k = 0; k < list.length; k++) {
            const p = list[k];
            p.visible = false;
            p.enabled = false;
            p.opacity = 0;
        }

        // start the incoming page from the top and fade it in
        if (inn.flick)
            inn.flick.contentY = 0;
        inn.visible = true;
        inn.enabled = true;
        inn.opacity = 0;
        pageFade.target = inn;
        pageFade.start();
    }

    // background drag surface: press anywhere that isn't a control to move
    MouseArea {
        id: bgDrag
        anchors.fill: parent
        onPressed: root.startSystemMove()
        onDoubleClicked: root.maximized = !root.maximized
    }

    // ---- the panel: one continuous surface that fills the whole window,
    // with a single pill-shaped notch cut into the top centre for the dock.
    // Drawn as one path (no seams, no filler boxes) so it reads as a solid,
    // natural sheet. ---------------------------------------------------------
    property real notchPadX: 6            // tight horizontal gap around the dock
    property real notchPadBottom: 14      // gap below the dock capsule (the "dip")

    Shape {
        id: panel
        anchors.fill: parent
        antialiasing: true

        readonly property real holeX: dock.x - root.notchPadX
        readonly property real holeY: Math.max(2, dock.y - 2)
        readonly property real holeW: dock.width + root.notchPadX * 2
        readonly property real holeH: dock.y + dock.height + root.notchPadBottom - panel.holeY
        // match the dock capsule's own end radius so the cut hugs it evenly
        readonly property real holeR: Math.round(dock.height / 2)

        // where content starts: right below the notch
        readonly property real contentTop: panel.holeY + panel.holeH + 8

        ShapePath {
            fillColor: Theme.surfacePanel()
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill

            // outer boundary = the full window (reaches every corner exactly)
            startX: 0
            startY: 0
            PathLine { x: panel.width; y: 0 }
            PathLine { x: panel.width; y: panel.height }
            PathLine { x: 0; y: panel.height }
            PathLine { x: 0; y: 0 }

            // notch cut-out: a rounded pill around the dock
            PathMove { x: panel.holeX + panel.holeR; y: panel.holeY }
            PathLine { x: panel.holeX + panel.holeW - panel.holeR; y: panel.holeY }
            PathArc { x: panel.holeX + panel.holeW; y: panel.holeY + panel.holeR; radiusX: panel.holeR; radiusY: panel.holeR }
            PathLine { x: panel.holeX + panel.holeW; y: panel.holeY + panel.holeH - panel.holeR }
            PathArc { x: panel.holeX + panel.holeW - panel.holeR; y: panel.holeY + panel.holeH; radiusX: panel.holeR; radiusY: panel.holeR }
            PathLine { x: panel.holeX + panel.holeR; y: panel.holeY + panel.holeH }
            PathArc { x: panel.holeX; y: panel.holeY + panel.holeH - panel.holeR; radiusX: panel.holeR; radiusY: panel.holeR }
            PathLine { x: panel.holeX; y: panel.holeY + panel.holeR }
            PathArc { x: panel.holeX + panel.holeR; y: panel.holeY; radiusX: panel.holeR; radiusY: panel.holeR }
        }
    }

    // content area: sits below the notch, inside the panel
    Item {
        id: pageHost
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.top: parent.top
        anchors.topMargin: panel.contentTop
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12

        OverviewPage { id: overview; anchors.fill: parent; z: 2 }
        AppearancePage { id: appearance; anchors.fill: parent; visible: false; enabled: false; opacity: 0 }
        BarPage { id: barPage; anchors.fill: parent; visible: false; enabled: false; opacity: 0 }
        IdlePage { id: idlePage; anchors.fill: parent; visible: false; enabled: false; opacity: 0 }
        KeybindsPage { id: keybinds; anchors.fill: parent; visible: false; enabled: false; opacity: 0 }
        ActionsPage { id: actions; anchors.fill: parent; visible: false; enabled: false; opacity: 0 }

        NumberAnimation {
            id: pageFade
            property: "opacity"
            from: 0
            to: 1
            duration: 230
            easing.type: Easing.OutCubic
        }
    }

    // ---- dock: floats inside the notch cut into the panel -----------------------
    TopDock {
        id: dock
        anchors.top: parent.top
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        entries: root.dockEntries
        currentIndex: root.current
        onActivate: i => root.navTo(i)
    }

    // ---- window controls (glass circles, top-right over the panel) --------------
    Row {
        id: windowButtons
        anchors.top: parent.top
        anchors.topMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 14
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

    component WindowCtrlButton: Item {
        id: wcb

        property string icon: ""
        property color hoverColor: Theme.onSurface
        property color onClickColor: Theme.onSurface
        signal clicked

        width: 30
        height: 30

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: hover.hovered
                   ? Qt.rgba(wcb.hoverColor.r, wcb.hoverColor.g, wcb.hoverColor.b, 0.16)
                   : Theme.layer(Theme.surfaceContainerHighest, 2)
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        MatIcon {
            anchors.fill: parent
            anchors.margins: 6
            text: wcb.icon
            size: 17
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: hover.hovered ? wcb.onClickColor : Theme.onSurfaceVariant
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        HoverHandler { id: hover }
        TapHandler { onTapped: wcb.clicked() }
    }

    // ---- IPC handlers ----------------------------------------------------------
    IpcHandler {
        target: "window"

        function maximize(): void { root.maximized = !root.maximized; }
        function close(): void { Qt.quit(); }
        function toast(msg: string): void { Store.toast(msg); }
        function page(n: int): void { root.navTo(n); }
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
