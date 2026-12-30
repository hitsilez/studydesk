import QtQuick
import QtQuick.Layouts
import Quickshell.Io

ColumnLayout {
    id: c
    property string target: ""
    property bool secure: false
    property bool asking: false
    property bool triedPass: false
    property bool showPass: false
    property string status: ""
    property string err: ""
    property var known: []
    function forget(ssid) {
        if (run.running || forgetProc.running) return
        c.forgetName = ssid
        c.asking = false
        c.err = ""
        c.status = "FORGETTING " + ssid.toUpperCase() + " ..."
        forgetProc.command = ["nmcli", "connection", "delete", "id", ssid]
        forgetProc.running = true
    }
    signal changed()
    Process {
        id: knownProc
        command: ["nmcli", "-t", "-f", "NAME", "connection", "show"]
        stdout: SplitParser { onRead: data => c.known.push(data.trim()) }
        onStarted: c.known = []
    }
    Component.onCompleted: knownProc.running = true
    property string forgetName: ""
    Process {
        id: forgetProc
        onExited: code => {
            c.status = code === 0 ? "FORGOT " + c.forgetName.toUpperCase() : "FAILED TO FORGET " + c.forgetName.toUpperCase()
            knownProc.running = true
            c.changed()
        }
    }

    Layout.fillWidth: true
    spacing: 6
    visible: asking || status.length > 0

    onAskingChanged: { if (asking) Qt.callLater(() => pass.forceActiveFocus()) }

    function begin(ssid, isSecure, active) {
        if (active || run.running) return
        c.target = ssid
        c.secure = isSecure
        c.asking = false
        c.triedPass = false
        if (isSecure && c.known.indexOf(ssid) < 0) { c.status = "PASSWORD NEEDED FOR " + ssid.toUpperCase(); c.asking = true; return }
        c.err = ""
        c.status = "CONNECTING TO " + ssid.toUpperCase() + " ..."
        run.command = ["nmcli", "-w", "20", "device", "wifi", "connect", ssid]
        run.running = true
    }

    function submit() {
        if (run.running || pass.text.length === 0) return
        c.err = ""
        c.triedPass = true
        c.asking = false
        c.status = "CONNECTING TO " + c.target.toUpperCase() + " ..."
        run.command = ["nmcli", "-w", "20", "device", "wifi", "connect", c.target, "password", pass.text]
        run.running = true
    }

    Process {
        id: run
        stderr: SplitParser { onRead: data => c.err += data + " " }
        onExited: code => {
            if (code === 0) {
                c.status = "CONNECTED TO " + c.target.toUpperCase()
                c.asking = false
                pass.text = ""
                knownProc.running = true
            } else if (c.triedPass) {
                c.status = "FAILED - WRONG PASSWORD OR NO CONNECTION"
                c.asking = true
            } else if (c.secure && /secrets/i.test(c.err)) {
                c.status = "PASSWORD NEEDED FOR " + c.target.toUpperCase()
                c.asking = true
            } else {
                c.status = "FAILED TO CONNECT TO " + c.target.toUpperCase()
            }
            c.changed()
        }
    }

    Text {
        visible: c.status.length > 0
        text: c.status
        color: c.status.indexOf("FAILED") >= 0 ? Colors.alert : Colors.accent
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    RowLayout {
        visible: c.asking
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "PASSWORD >"
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            color: "transparent"
            border.width: 1
            border.color: Colors.accent

            TextInput {
                id: pass
                anchors.fill: parent
                anchors.margins: 5
                clip: true
                echoMode: c.showPass ? TextInput.Normal : TextInput.Password
                color: Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                cursorDelegate: Rectangle { width: 2; color: Colors.accent }
                onAccepted: c.submit()
                Keys.onEscapePressed: { c.asking = false; c.status = ""; pass.text = "" }
            }
        }

        Rectangle {
            Layout.preferredWidth: 56
            Layout.preferredHeight: 24
            color: showArea.containsMouse ? Qt.alpha(Colors.accent, showArea.pressed ? 0.18 : 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: showArea.pressed ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: Colors.accent
            Text { anchors.centerIn: parent; text: c.showPass ? "HIDE" : "SHOW"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { id: showArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.showPass = !c.showPass }
        }

        Rectangle {
            Layout.preferredWidth: 76
            Layout.preferredHeight: 24
            color: connArea.containsMouse ? Qt.alpha(Colors.accent, connArea.pressed ? 0.18 : 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: connArea.pressed ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: Colors.accent
            Text { anchors.centerIn: parent; text: "CONNECT"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { id: connArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.submit() }
        }
    }
}
