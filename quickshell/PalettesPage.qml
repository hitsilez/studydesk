import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: page
    spacing: 14

    readonly property string tool: Quickshell.env("HOME") + "/studydesk/bin/accent"
    readonly property var swatches: [
        { name: "GOLD", hex: "#e0b84f" }, { name: "ORANGE", hex: "#ff7b3d" },
        { name: "RED", hex: "#f7768e" }, { name: "PINK", hex: "#ff78bd" },
        { name: "PURPLE", hex: "#bb9af7" }, { name: "BLUE", hex: "#7aa2f7" },
        { name: "CYAN", hex: "#36d9ff" }, { name: "TEAL", hex: "#2ec4b6" },
        { name: "GREEN", hex: "#9ece6a" }, { name: "STEEL", hex: "#8fa3bf" },
        { name: "SAND", hex: "#d6b56d" }, { name: "WHITE", hex: "#f2f2f4" }
    ]

    function apply(hex) { Quickshell.execDetached([page.tool, hex]) }

    PageTitle { title: "Colour palettes"; note: "Customization - accent colour for this theme" }

    GridLayout {
        columns: 6
        columnSpacing: 10
        rowSpacing: 12
        Layout.fillWidth: true

        Repeater {
            model: page.swatches
            delegate: Column {
                id: cell
                required property var modelData
                readonly property bool on: Colors.accent.toString().toLowerCase() === modelData.hex
                spacing: 4
                Layout.fillWidth: true

                Rectangle {
                    width: parent.width
                    height: 40
                    color: cell.modelData.hex
                    border.width: cell.on ? 2 : 1
                    border.color: cell.on ? Colors.fg : Qt.alpha(Colors.fg, 0.35)
                    MouseArea { anchors.fill: parent; onClicked: page.apply(cell.modelData.hex) }
                }

                Text {
                    text: cell.on ? "[" + cell.modelData.name + "]" : cell.modelData.name
                    color: cell.on ? Colors.accent : Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }
            }
        }
    }

    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.fg, 0.25) }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text { text: "CUSTOM"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }

        Rectangle {
            Layout.preferredWidth: 110
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: 1
            border.color: hex.activeFocus ? Colors.accent : Qt.alpha(Colors.fg, 0.5)

            TextInput {
                id: hex
                anchors.fill: parent
                anchors.margins: 6
                clip: true
                maximumLength: 7
                color: Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                cursorDelegate: Rectangle { width: 2; color: Colors.accent }
                validator: RegularExpressionValidator { regularExpression: /^#[0-9a-fA-F]{0,6}$/ }
                onAccepted: { if (text.length === 7) page.apply(text) }

                Text {
                    visible: hex.text.length === 0 && !hex.activeFocus
                    text: "#rrggbb"
                    color: Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }
            }
        }

        Text { text: "ENTER TO APPLY"; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
        Item { Layout.fillWidth: true }

        Rectangle {
            Layout.preferredWidth: 112
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: 1
            border.color: resetArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "THEME DEFAULT"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { id: resetArea; anchors.fill: parent; hoverEnabled: true; onClicked: Quickshell.execDetached([page.tool, "reset"]) }
        }
    }

    Item { Layout.fillHeight: true }

    Text {
        text: "EACH THEME REMEMBERS ITS OWN ACCENT"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
    }
}
