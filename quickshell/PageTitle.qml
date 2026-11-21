import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: t
    property string title: ""
    property string note: ""
    Layout.fillWidth: true
    spacing: 6

    Text {
        text: t.title.toUpperCase()
        color: Colors.accent
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 16
        font.bold: true
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 12
        Rectangle { y: 5; width: parent.width; height: 1; color: Qt.alpha(Colors.accent, 0.6) }
        Rectangle { y: 1; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }
        Rectangle { x: parent.width - 1; y: 1; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }
    }

    Text {
        visible: t.note.length > 0
        text: t.note
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
        Layout.bottomMargin: 6
    }
}
