import QtQuick
import Quickshell.Io

Rectangle {
    id: box
    property int signal: 0
    property bool linked: false
    property bool found: false
    readonly property int level: !linked ? 0 : (signal >= 75 ? 4 : (signal >= 50 ? 3 : (signal >= 25 ? 2 : 1)))

    width: 92
    height: 26
    color: Colors.glass
    border.color: Qt.alpha(Colors.fg, 0.55)
    border.width: 1

    Process {
        id: poll
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL", "device", "wifi", "list", "--rescan", "no"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split(":")
                if (p[0] === "*") {
                    box.found = true
                    box.signal = parseInt(p[1]) || 0
                }
            }
        }
        onStarted: box.found = false
        onExited: box.linked = box.found
    }

    Timer {
        interval: 6000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: { if (!poll.running) poll.running = true }
    }

    Text {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: box.linked ? "WIFI" : "NO LINK"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    Repeater {
        model: 4
        delegate: Rectangle {
            required property int index
            x: 58 + index * 7
            y: 20 - height
            width: 4
            height: 5 + index * 3
            color: index < box.level ? Colors.accent : "transparent"
            border.color: index < box.level ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
            border.width: 1
        }
    }
}
