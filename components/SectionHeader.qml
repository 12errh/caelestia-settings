import QtQuick
import ".."

// Caelestia SectionHeader: small onSurfaceVariant label above a row group.
StyledText {
    property bool first: false

    width: parent ? parent.width : 0
    topPadding: first ? Theme.sSmall : Theme.sXLarge
    bottomPadding: Theme.sSmall
    leftPadding: Theme.pSmall

    color: Theme.onSurfaceVariant
    font.pixelSize: Theme.fSmaller
    font.weight: Font.Medium
    elide: Text.ElideRight
}
