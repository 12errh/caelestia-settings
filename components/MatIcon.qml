import QtQuick
import ".."

// Caelestia MaterialIcon equivalent (Material Symbols Rounded, variable font).
Text {
    property int size: 20
    property int weight: Font.Normal  // 400 normal, 500 medium
    property int fill: 0
    property int grade: Theme.light ? 0 : -25

    text: ""
    color: Theme.onSurfaceVariant
    font.family: Theme.iconFamily
    font.pixelSize: size
    font.weight: weight
    font.variableAxes: ({
        "FILL": fill,
        "wght": weight,
        "GRAD": grade,
        "opsz": size
    })

    renderType: Text.NativeRendering
    Behavior on color { ColorAnimation { duration: 200 } }
}
