import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property int navIndex: 0

    onKeyboardActiveChanged: {
        if (keyboardActive && visible)
            Qt.callLater(() => page.forceActiveFocus())
    }

    Keys.priority: Keys.AfterItem
    Keys.onPressed: event => {
        if (!page.keyboardActive) return
        if (event.key === Qt.Key_Up) {
            page.navIndex = Math.max(0, page.navIndex - 1)
            event.accepted = true
        } else if (event.key === Qt.Key_Down) {
            page.navIndex = Math.min(page.bars.length - 1, page.navIndex + 1)
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            page.choose(page.bars[page.navIndex].key)
            event.accepted = true
        }
    }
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
            required property int index
            readonly property bool on: modelData.key === page.current
            readonly property bool sel: page.keyboardActive && page.navIndex === index
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(58, col.implicitHeight + 20)
            color: (on || sel) ? Qt.alpha(Colors.accent, 0.12) : (area.containsMouse ? Qt.alpha(Colors.accent, area.pressed ? 0.16 : 0.06) : "transparent")
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: area.pressed ? 0.99 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: (on || sel) ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: (area.containsMouse && !card.on) ? parent.height - 12 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }

            Column {
                id: col
                anchors.verticalCenter: parent.verticalCenter
                x: 14 + ((area.containsMouse && !card.on) ? 4 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                width: parent.width - 96
                spacing: 4
                Text { text: card.modelData.name; color: (card.on || area.containsMouse) ? Colors.accent : Colors.fg; Behavior on color { ColorAnimation { duration: 100 } } font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                Text { width: parent.width; wrapMode: Text.Wrap; text: card.modelData.note; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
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
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { page.navIndex = card.index; page.choose(card.modelData.key) } }
        }
    }

    Item { Layout.fillHeight: true }
}
