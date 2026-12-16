import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property string current: "blueprint"
    readonly property string stateFile: Quickshell.env("HOME") + "/studydesk/state/bar"
    readonly property var bars: [
        { key: "blueprint", name: "BLUEPRINT", note: "Your original bar. Boxed blueprint drawing, the lightest option." },
        { key: "space", name: "SPACE LITE", note: "Bracketed pill with a glowing workspace star. Light, with no background work." },
        { key: "elifouts", name: "SPACE FULL", note: "Bar by elifouts: hover menus, music panel, timer, volume and more. Uses a little more power." }
    ]

    FileView {
        path: page.stateFile
        watchChanges: true
        onLoaded: page.current = text().trim()
        onFileChanged: reload()
        onLoadFailed: page.current = "blueprint"
    }

    Process { id: setter }
    function choose(key) {
        if (key === page.current) return
        setter.command = ["sh", "-c", "echo " + key + " > " + page.stateFile]
        setter.running = true
    }

    PageTitle { title: "Top bar"; note: "Customization - choose your top bar" }

    Repeater {
        model: page.bars
        delegate: Rectangle {
            id: card
            required property var modelData
            readonly property bool on: modelData.key === page.current
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            color: on ? Qt.alpha(Colors.accent, 0.08) : "transparent"
            border.width: 1
            border.color: on ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.fg, 0.7) : Qt.alpha(Colors.fg, 0.3))

            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: 14
                spacing: 4
                Text { text: card.modelData.name; color: card.on ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                Text { text: card.modelData.note; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            }
            Text {
                visible: card.on
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "[IN USE]"
                color: Colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: page.choose(card.modelData.key) }
        }
    }

    Item { Layout.fillHeight: true }
}
