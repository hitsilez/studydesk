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
            page.navIndex = Math.min(page.levels.length, page.navIndex + 1)
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (page.navIndex === 0) page.write(!page.on, page.temp)
            else page.write(true, page.levels[page.navIndex - 1].t)
            event.accepted = true
        }
    }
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
            color: toggleArea.containsMouse ? Qt.alpha(Colors.accent, 0.1) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            border.width: 1
            border.color: (page.on || toggleArea.containsMouse || (page.keyboardActive && page.navIndex === 0)) ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle { x: page.on ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.on ? Colors.accent : Colors.muted }
            MouseArea { id: toggleArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { page.navIndex = 0; page.write(!page.on, page.temp) } }
        }
        Text { text: page.on ? "ON" : "OFF"; color: page.on ? Colors.accent : Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.preferredWidth: 24 }
    }

    Repeater {
        model: page.levels
        delegate: Rectangle {
            id: card
            required property var modelData
            required property int index
            readonly property bool sel: page.on && page.temp === modelData.t
            readonly property bool ksel: page.keyboardActive && page.navIndex === (index + 1)
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(58, col.implicitHeight + 20)
            color: (sel || ksel) ? Qt.alpha(Colors.accent, 0.12) : (area.containsMouse ? Qt.alpha(Colors.accent, area.pressed ? 0.16 : 0.06) : "transparent")
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: area.pressed ? 0.99 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: (sel || ksel) ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: (area.containsMouse && !card.sel) ? parent.height - 12 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }

            Column {
                id: col
                anchors.verticalCenter: parent.verticalCenter
                x: 14 + ((area.containsMouse && !card.sel) ? 4 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                width: parent.width - 96
                spacing: 4
                Text { text: card.modelData.name + "  " + card.modelData.t + "K"; color: (card.sel || area.containsMouse) ? Colors.accent : Colors.fg; Behavior on color { ColorAnimation { duration: 100 } } font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                Text { width: parent.width; wrapMode: Text.Wrap; text: card.modelData.note; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            }
            Text { visible: card.sel; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: "[IN USE]"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { page.navIndex = card.index + 1; page.write(true, card.modelData.t) } }
        }
    }

    Item { Layout.fillHeight: true }
}
