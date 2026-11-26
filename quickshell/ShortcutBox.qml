import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: box
    property string role: "browser"
    property string shortcut: ""
    property bool editing: false
    property string msg: ""
    property var mods: ({ SUPER: true, SHIFT: false, CTRL: false, ALT: false })
    readonly property string tool: Quickshell.env("HOME") + "/studydesk/bin/keybinds"
    readonly property string mono: "JetBrainsMono Nerd Font"

    implicitWidth: row.implicitWidth
    implicitHeight: 20

    function keyName(k) {
        if (k >= Qt.Key_A && k <= Qt.Key_Z) return String.fromCharCode(k)
        if (k >= Qt.Key_0 && k <= Qt.Key_9) return String.fromCharCode(k)
        if (k >= Qt.Key_F1 && k <= Qt.Key_F12) return "F" + (k - Qt.Key_F1 + 1)
        const m = {}
        m[Qt.Key_Space] = "Space"; m[Qt.Key_Return] = "Return"; m[Qt.Key_Tab] = "Tab"
        m[Qt.Key_Left] = "left"; m[Qt.Key_Right] = "right"; m[Qt.Key_Up] = "up"; m[Qt.Key_Down] = "down"
        m[Qt.Key_Comma] = "comma"; m[Qt.Key_Period] = "period"; m[Qt.Key_Minus] = "minus"
        return m[k] || ""
    }

    function pressed(event) {
        event.accepted = true
        const k = event.key
        if (k === Qt.Key_Escape) { box.editing = false; box.msg = ""; return }
        if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R].indexOf(k) >= 0) return
        const n = keyName(k)
        if (n === "") { box.msg = "BAD KEY"; return }
        if (!box.mods.SUPER && !box.mods.ALT) { box.msg = "ADD SUPER/ALT"; return }
        const combo = ["SUPER", "SHIFT", "CTRL", "ALT"].filter(m => box.mods[m]).concat([n]).join(" + ")
        Quickshell.execDetached([box.tool, "role", box.role, combo])
        box.editing = false
        box.msg = ""
        refresh.start()
    }

    onEditingChanged: { if (editing) Qt.callLater(() => cap.forceActiveFocus()) }
    onVisibleChanged: { if (visible && !getProc.running) getProc.running = true }
    Component.onCompleted: getProc.running = true

    Timer { id: refresh; interval: 700; onTriggered: { if (!getProc.running) getProc.running = true } }

    Process {
        id: getProc
        command: [box.tool, "getrole", box.role]
        stdout: SplitParser { onRead: data => box.shortcut = data.trim() }
        onStarted: box.shortcut = ""
    }

    Row {
        id: row
        spacing: 6
        height: 20

        Text {
            visible: !box.editing
            anchors.verticalCenter: parent.verticalCenter
            text: "SHORTCUT"
            color: Colors.muted
            font.family: box.mono
            font.pixelSize: 9
        }

        Rectangle {
            visible: !box.editing
            width: label.implicitWidth + 16
            height: 20
            color: "transparent"
            border.width: 1
            border.color: openArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Text {
                id: label
                anchors.centerIn: parent
                text: box.shortcut !== "" ? box.shortcut.toUpperCase() : "NONE"
                color: box.shortcut !== "" ? Colors.accent : Colors.muted
                font.family: box.mono
                font.pixelSize: 9
            }
            MouseArea { id: openArea; anchors.fill: parent; hoverEnabled: true; onClicked: box.editing = true }
        }

        Repeater {
            model: ["SUPER", "SHIFT", "CTRL", "ALT"]
            delegate: Rectangle {
                required property string modelData
                visible: box.editing
                width: tl.implicitWidth + 12
                height: 20
                color: box.mods[modelData] ? Colors.accent : "transparent"
                border.width: 1
                border.color: box.mods[modelData] ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
                Text {
                    id: tl
                    anchors.centerIn: parent
                    text: modelData
                    color: box.mods[modelData] ? Colors.bg : Colors.fg
                    font.family: box.mono
                    font.pixelSize: 8
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: box.mods = Object.assign({}, box.mods, { [modelData]: !box.mods[modelData] })
                }
            }
        }

        Item {
            id: cap
            visible: box.editing
            width: 96
            height: 20
            focus: box.editing
            Keys.onPressed: event => box.pressed(event)
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: box.msg !== "" ? Colors.alert : Colors.accent
            }
            Text {
                anchors.centerIn: parent
                text: box.msg !== "" ? box.msg : "PRESS A KEY"
                color: box.msg !== "" ? Colors.alert : Colors.accent
                font.family: box.mono
                font.pixelSize: 8
            }
        }

        Rectangle {
            visible: box.editing
            width: 46
            height: 20
            color: "transparent"
            border.width: 1
            border.color: clearArea.containsMouse ? Colors.alert : Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "CLEAR"; color: Colors.fg; font.family: box.mono; font.pixelSize: 8 }
            MouseArea {
                id: clearArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: { Quickshell.execDetached([box.tool, "role", box.role, ""]); box.editing = false; box.msg = ""; refresh.start() }
            }
        }
    }
}
