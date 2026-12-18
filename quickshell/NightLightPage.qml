import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property bool on: false
    property int temp: 4200
    readonly property string stateFile: Quickshell.env("HOME") + "/studydesk/state/nightlight"
    readonly property var levels: [
        { name: "SOFT", t: 5000, note: "Slightly warm. Good for the early evening." },
        { name: "MEDIUM", t: 4200, note: "A comfortable evening setting." },
        { name: "STRONG", t: 3500, note: "Very warm. Easy on the eyes late at night." }
    ]

    FileView {
        path: page.stateFile
        watchChanges: true
        onLoaded: { const p = text().trim().split(/\s+/); page.on = p[0] === "on"; page.temp = parseInt(p[1]) || 4200 }
        onFileChanged: reload()
        onLoadFailed: page.on = false
    }

    Process { id: setter }
    function write(on, t) {
        setter.command = ["sh", "-c", "echo '" + (on ? "on " + t : "off") + "' > " + page.stateFile]
        setter.running = true
        page.on = on
        page.temp = t
    }

    PageTitle { title: "Night light"; note: "Customization - warm colours for the evening" }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        Text { text: "NIGHT LIGHT"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.fillWidth: true }
        Rectangle {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 20
            color: "transparent"
            border.width: 1
            border.color: page.on ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle { x: page.on ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.on ? Colors.accent : Colors.muted }
            MouseArea { anchors.fill: parent; onClicked: page.write(!page.on, page.temp) }
        }
        Text { text: page.on ? "ON" : "OFF"; color: page.on ? Colors.accent : Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.preferredWidth: 24 }
    }

    Repeater {
        model: page.levels
        delegate: Rectangle {
            id: card
            required property var modelData
            readonly property bool sel: page.on && page.temp === modelData.t
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            color: sel ? Qt.alpha(Colors.accent, 0.08) : "transparent"
            border.width: 1
            border.color: sel ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.fg, 0.7) : Qt.alpha(Colors.fg, 0.3))
            Column {
                anchors.verticalCenter: parent.verticalCenter
                x: 14
                spacing: 4
                Text { text: card.modelData.name + "  " + card.modelData.t + "K"; color: card.sel ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                Text { text: card.modelData.note; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            }
            Text { visible: card.sel; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: "[IN USE]"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: page.write(true, card.modelData.t) }
        }
    }

    Item { Layout.fillHeight: true }
}
