import QtQuick
import ".."

// Caelestia StyledText equivalent: native rendering, Rubik, M3 onSurface.
Text {
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    color: Theme.onSurface
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fNormal

    Behavior on color { ColorAnimation { duration: 200 } }
}
