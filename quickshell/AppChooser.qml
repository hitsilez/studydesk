import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: ch
    property string category: "browser"
    property string label: "BROWSER"
    property var apps: []
    property var scratch: []
    property string current: ""
    readonly property string tool: Quickshell.env("HOME") + "/studydesk/bin/defaultapps"

    Layout.fillWidth: true
    spacing: 6

    function reload() {
        if (!listProc.running) listProc.running = true
        if (!getProc.running) getProc.running = true
    }

    onVisibleChanged: { if (visible) reload() }
    Component.onCompleted: reload()

    Process {
        id: listProc
        command: [ch.tool, "list", ch.category]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length >= 2) ch.scratch.push({ id: p[0], name: p.slice(1).join("|") })
            }
        }
        onStarted: ch.scratch = []
        onExited: ch.apps = ch.scratch.slice()
    }

    Process {
        id: getProc
        command: [ch.tool, "get", ch.category]
        stdout: SplitParser { onRead: data => ch.current = data.trim() }
    }

    Process { id: setProc; onExited: ch.reload() }

    RowLayout {
        Layout.fillWidth: true
        Text { text: ch.label; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; Layout.fillWidth: true }
        ShortcutBox { role: ch.category }
    }

    Text {
        visible: ch.apps.length === 0
        text: "NO APPS INSTALLED FOR THIS TYPE"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: ch.apps

            delegate: Rectangle {
                id: box
                required property var modelData
                readonly property bool on: modelData.id === ch.current

                width: content.implicitWidth + 24
                height: 28
                color: on ? Qt.alpha(Colors.accent, 0.12) : (area.containsMouse ? Qt.alpha(Colors.accent, area.pressed ? 0.16 : 0.06) : "transparent")
                Behavior on color { ColorAnimation { duration: 100 } }
                scale: area.pressed ? 0.97 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
                border.width: 1
                border.color: on ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.35))

                Rectangle {
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2
                    height: (area.containsMouse && !box.on) ? parent.height - 8 : 0
                    color: Colors.accent
                    Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                }

                Row {
                    id: content
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.round((parent.width - width) / 2) + ((area.containsMouse && !box.on) ? 2 : 0)
                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    spacing: 8
                    Text {
                        text: box.modelData.name
                        color: (box.on || area.containsMouse) ? Colors.accent : Colors.fg
                        Behavior on color { ColorAnimation { duration: 100 } }
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }
                    Text {
                        visible: box.on
                        text: "[DEFAULT]"
                        color: Colors.accent
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        setProc.command = [ch.tool, "set", ch.category, box.modelData.id]
                        setProc.running = true
                    }
                }
            }
        }
    }
}
