import QtQuick
import QtQuick.Layouts
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property string device: ""
    property string scratch: ""
    property bool desktop: false
    property int quality: 1
    readonly property var presets: [["640", "20", "2M"], ["1024", "30", "4M"], ["1920", "60", "8M"]]

    function refresh() { if (!listProc.running) listProc.running = true }

    function toggle() {
        if (mirror.running) { mirror.running = false; return }
        if (page.device.length === 0) return
        page.desktop = false
        const p = page.presets[page.quality]
        mirror.command = ["scrcpy", "-m", p[0], "--max-fps", p[1], "-b", p[2]]
        mirror.running = true
    }

    function toggleDesktop() {
        if (mirror.running) { mirror.running = false; return }
        if (page.device.length === 0) return
        page.desktop = true
        const p = page.presets[page.quality]
        mirror.command = ["scrcpy", "--new-display=1920x1080/160", "--max-fps", p[1], "-b", p[2]]
        mirror.running = true
    }

    onVisibleChanged: { if (visible) refresh() }
    Timer { interval: 3000; running: page.visible; repeat: true; onTriggered: page.refresh() }

    Process {
        id: listProc
        command: ["sh", "-c", "adb devices | awk 'NR>1 && $2==\"device\" {print $1}'"]
        stdout: SplitParser { onRead: data => page.scratch = data.trim() }
        onStarted: page.scratch = ""
        onExited: page.device = page.scratch
    }

    Process { id: mirror }

    PageTitle { title: "Phone mirroring"; note: "Connections - show your phone on this screen" }

    Text {
        text: mirror.running ? "MIRRORING ..." : (page.device.length > 0 ? "PHONE CONNECTED: " + page.device : "NO PHONE FOUND - PLUG IN THE USB CABLE AND ALLOW USB DEBUGGING")
        color: page.device.length > 0 || mirror.running ? Colors.accent : Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    RowLayout {
        spacing: 8
        opacity: mirror.running ? 0.5 : 1
        Text { text: "QUALITY >"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
        Repeater {
            model: ["LOW", "MEDIUM", "HIGH"]
            delegate: Rectangle {
                required property int index
                required property string modelData
                Layout.preferredWidth: 76
                Layout.preferredHeight: 24
                color: page.quality === index ? Qt.alpha(Colors.accent, 0.15) : "transparent"
                border.width: 1
                border.color: page.quality === index ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
                Text { anchors.centerIn: parent; text: modelData; color: page.quality === index ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                MouseArea { anchors.fill: parent; onClicked: { if (!mirror.running) page.quality = index } }
            }
        }
    }

    Rectangle {
        Layout.preferredWidth: 170
        Layout.preferredHeight: 28
        color: "transparent"
        border.width: 1
        border.color: (page.device.length > 0 || mirror.running) ? Colors.accent : Qt.alpha(Colors.fg, 0.3)
        Text {
            anchors.centerIn: parent
            text: mirror.running ? "STOP" : "START MIRRORING"
            color: (page.device.length > 0 || mirror.running) ? Colors.accent : Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
        MouseArea { anchors.fill: parent; onClicked: page.toggle() }
    }

    Rectangle {
        Layout.preferredWidth: 170
        Layout.preferredHeight: 28
        color: "transparent"
        border.width: 1
        border.color: (page.device.length > 0 || mirror.running) ? Colors.accent : Qt.alpha(Colors.fg, 0.3)
        Text {
            anchors.centerIn: parent
            text: mirror.running && page.desktop ? "STOP" : "DESKTOP MODE"
            color: (page.device.length > 0 || mirror.running) ? Colors.accent : Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
        MouseArea { anchors.fill: parent; onClicked: page.toggleDesktop() }
    }

    Item { Layout.fillHeight: true }
}
