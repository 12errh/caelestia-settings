import QtQuick
import QtQuick.Controls
import ".."

ComboBox {
    id: combo
    background: Rectangle {
        radius: 12
        color: Theme.surfaceHighest
        border.width: 1
        border.color: Theme.outline
    }
    contentItem: Text {
        text: combo.displayText
        color: Theme.onSurface
        font.pixelSize: 12
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 30
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
    delegate: ItemDelegate {
        required property var model
        required property int index
        width: combo.width
        contentItem: Text {
            text: model[combo.textRole]
            color: Theme.onSurface
            font.pixelSize: 12
            verticalAlignment: Text.AlignVCenter
        }
        highlighted: combo.highlightedIndex === index
        background: Rectangle {
            color: parent.highlighted ? Theme.primaryContainer : "transparent"
            radius: 8
        }
    }
    popup: Popup {
        y: combo.height + 4
        width: combo.width
        padding: 4
        background: Rectangle { radius: 14; color: Theme.surface; border.width: 1; border.color: Theme.outline }
        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: combo.popup.visible ? combo.delegateModel : null
            currentIndex: combo.highlightedIndex
        }
    }
}
