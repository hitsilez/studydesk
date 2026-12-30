import QtQuick
import QtQuick.Layouts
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
        if (event.key === Qt.Key_Left && page.navIndex > 0 && page.navIndex <= 2) {
            page.navIndex--
            event.accepted = true
        } else if (event.key === Qt.Key_Right && page.navIndex < 2) {
            page.navIndex++
            event.accepted = true
        } else if (event.key === Qt.Key_Up) {
            if (page.navIndex >= 4) page.navIndex = 3
            else if (page.navIndex === 3) page.navIndex = page.quality
            event.accepted = true
        } else if (event.key === Qt.Key_Down) {
            if (page.navIndex <= 2) page.navIndex = 3
            else if (page.navIndex === 3) page.navIndex = 4
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (page.navIndex <= 2 && !mirror.running) page.quality = page.navIndex
            else if (page.navIndex === 3) page.toggle()
            else if (page.navIndex === 4) page.toggleDesktop()
            event.accepted = true
        }
    }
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
                id: qbtn
                required property int index
                required property string modelData
                readonly property bool sel: page.quality === index
                readonly property bool ksel: page.keyboardActive && page.navIndex === index
                Layout.preferredWidth: 76
                Layout.preferredHeight: 24
                color: sel ? Qt.alpha(Colors.accent, 0.15) : (qArea.containsMouse && !mirror.running ? Qt.alpha(Colors.accent, qArea.pressed ? 0.16 : 0.06) : "transparent")
                Behavior on color { ColorAnimation { duration: 100 } }
                scale: (!mirror.running && qArea.pressed) ? 0.97 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
                border.width: 1
                border.color: (sel || ksel) ? Colors.accent : (qArea.containsMouse && !mirror.running ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.4))
                Rectangle {
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2
                    height: (qArea.containsMouse && !qbtn.sel && !mirror.running) ? parent.height - 8 : 0
                    color: Colors.accent
                    Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.round((parent.width - width) / 2) + ((qArea.containsMouse && !qbtn.sel && !mirror.running) ? 3 : 0)
                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    text: qbtn.modelData
                    color: (qbtn.sel || (qArea.containsMouse && !mirror.running)) ? Colors.accent : Colors.fg
                    Behavior on color { ColorAnimation { duration: 100 } }
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
                MouseArea { id: qArea; anchors.fill: parent; hoverEnabled: true; cursorShape: mirror.running ? Qt.ArrowCursor : Qt.PointingHandCursor; onClicked: { if (!mirror.running) { page.navIndex = qbtn.index; page.quality = qbtn.index } } }
            }
        }
    }

    Rectangle {
        readonly property bool ready: page.device.length > 0 || mirror.running
        readonly property bool ksel: page.keyboardActive && page.navIndex === 3
        Layout.preferredWidth: 170
        Layout.preferredHeight: 28
        color: startArea.containsMouse ? Qt.alpha(ready ? Colors.accent : Colors.fg, startArea.pressed ? 0.16 : 0.06) : (ksel ? Qt.alpha(Colors.accent, 0.08) : "transparent")
        Behavior on color { ColorAnimation { duration: 100 } }
        scale: (ready && startArea.pressed) ? 0.98 : 1
        Behavior on scale { NumberAnimation { duration: 80 } }
        border.width: 1
        border.color: (ready || ksel) ? Colors.accent : (startArea.containsMouse ? Qt.alpha(Colors.fg, 0.6) : Qt.alpha(Colors.fg, 0.3))
        Rectangle {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: startArea.containsMouse ? parent.height - 8 : 0
            color: parent.ready ? Colors.accent : Qt.alpha(Colors.fg, 0.6)
            Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round((parent.width - width) / 2) + (startArea.containsMouse ? 3 : 0)
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            text: mirror.running ? "STOP" : "START MIRRORING"
            color: parent.ready ? Colors.accent : (startArea.containsMouse ? Colors.fg : Colors.muted)
            Behavior on color { ColorAnimation { duration: 100 } }
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
        MouseArea { id: startArea; anchors.fill: parent; hoverEnabled: true; cursorShape: parent.ready ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: { page.navIndex = 3; page.toggle() } }
    }

    Rectangle {
        readonly property bool ready: page.device.length > 0 || mirror.running
        readonly property bool ksel: page.keyboardActive && page.navIndex === 4
        Layout.preferredWidth: 170
        Layout.preferredHeight: 28
        color: deskArea.containsMouse ? Qt.alpha(ready ? Colors.accent : Colors.fg, deskArea.pressed ? 0.16 : 0.06) : (ksel ? Qt.alpha(Colors.accent, 0.08) : "transparent")
        Behavior on color { ColorAnimation { duration: 100 } }
        scale: (ready && deskArea.pressed) ? 0.98 : 1
        Behavior on scale { NumberAnimation { duration: 80 } }
        border.width: 1
        border.color: (ready || ksel) ? Colors.accent : (deskArea.containsMouse ? Qt.alpha(Colors.fg, 0.6) : Qt.alpha(Colors.fg, 0.3))
        Rectangle {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: deskArea.containsMouse ? parent.height - 8 : 0
            color: parent.ready ? Colors.accent : Qt.alpha(Colors.fg, 0.6)
            Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round((parent.width - width) / 2) + (deskArea.containsMouse ? 3 : 0)
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            text: mirror.running && page.desktop ? "STOP" : "DESKTOP MODE"
            color: parent.ready ? Colors.accent : (deskArea.containsMouse ? Colors.fg : Colors.muted)
            Behavior on color { ColorAnimation { duration: 100 } }
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
        MouseArea { id: deskArea; anchors.fill: parent; hoverEnabled: true; cursorShape: parent.ready ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: { page.navIndex = 4; page.toggleDesktop() } }
    }

    Item { Layout.fillHeight: true }
}
