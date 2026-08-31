import QtQuick
import ".."

// M3 state layer: hover/press tint that follows the parent's corner shape.
Rectangle {
    id: root

    property bool pressed: false
    property color tint: Theme.onSurface
    property real radiusOverride: -1
    property real topLeftRadiusOverride: -1
    property real topRightRadiusOverride: -1
    property real bottomLeftRadiusOverride: -1
    property real bottomRightRadiusOverride: -1

    topLeftRadius: topLeftRadiusOverride >= 0 ? topLeftRadiusOverride
        : radiusOverride >= 0 ? radiusOverride : parent && parent.radius ? parent.radius : 0
    topRightRadius: topRightRadiusOverride >= 0 ? topRightRadiusOverride
        : radiusOverride >= 0 ? radiusOverride : parent && parent.radius ? parent.radius : 0
    bottomLeftRadius: bottomLeftRadiusOverride >= 0 ? bottomLeftRadiusOverride
        : radiusOverride >= 0 ? radiusOverride : parent && parent.radius ? parent.radius : 0
    bottomRightRadius: bottomRightRadiusOverride >= 0 ? bottomRightRadiusOverride
        : radiusOverride >= 0 ? radiusOverride : parent && parent.radius ? parent.radius : 0

    anchors.fill: parent

    color: {
        const a = pressed ? 0.12 : hover.hovered ? 0.08 : 0;
        return Qt.rgba(tint.r, tint.g, tint.b, a);
    }

    HoverHandler { id: hover }
    Behavior on color { ColorAnimation { duration: 120 } }
}
