import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 8

    readonly property string home: Quickshell.env("HOME")
    readonly property string mono: "JetBrainsMono Nerd Font"
    property var rows: []
    property var scratch: []
    readonly property int conflicts: rows.filter(r => r.conflict).length

    function refresh() { if (!proc.running) proc.running = true }
    onVisibleChanged: { if (visible) refresh() }
    Component.onCompleted: refresh()

    Timer { id: later; interval: 900; onTriggered: page.refresh() }

    Process {
        id: proc
        command: [page.home + "/studydesk/bin/bindlist"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length >= 5) page.scratch.push({ keys: p[0], label: p[1], source: p[2], rid: p[3], conflict: p[4] === "1" })
            }
        }
        onStarted: page.scratch = []
        onExited: {
            const score = r => r.conflict ? 0 : (r.source === "custom" ? 1 : 2)
            page.rows = page.scratch.slice().sort((a, b) => (score(a) - score(b)) || a.keys.localeCompare(b.keys))
        }
    }

    PageTitle { title: "Keybinds"; note: page.rows.length + " SHORTCUTS  -  " + page.conflicts + " CONFLICTS" }

    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 3
        model: page.rows

        delegate: Rectangle {
            id: row
            required property var modelData
            width: ListView.view.width
            height: 28
            color: "transparent"
            border.width: 1
            border.color: modelData.conflict ? Colors.alert : Qt.alpha(Colors.fg, 0.2)

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 150
                elide: Text.ElideRight
                text: row.modelData.keys.toUpperCase()
                color: row.modelData.conflict ? Colors.alert : Colors.accent
                font.family: page.mono
                font.pixelSize: 10
                font.bold: true
            }

            Text {
                x: 168
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 168 - 112
                elide: Text.ElideRight
                text: row.modelData.label
                color: Colors.fg
                font.family: page.mono
                font.pixelSize: 10
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: row.modelData.source === "custom" ? 32 : 10
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.conflict ? "[CONFLICT]" : (row.modelData.source === "custom" ? "[CUSTOM]" : "[BUILT-IN]")
                color: row.modelData.conflict ? Colors.alert : (row.modelData.source === "custom" ? Colors.accent : Colors.muted)
                font.family: page.mono
                font.pixelSize: 8
            }

            Rectangle {
                visible: row.modelData.source === "custom"
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
                color: "transparent"
                border.width: 1
                border.color: delArea.containsMouse ? Colors.alert : Qt.alpha(Colors.fg, 0.4)
                Text { anchors.centerIn: parent; text: "x"; color: delArea.containsMouse ? Colors.alert : Colors.muted; font.family: page.mono; font.pixelSize: 10 }
                MouseArea {
                    id: delArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        Quickshell.execDetached([page.home + "/studydesk/bin/keybinds", "remove", row.modelData.rid])
                        later.start()
                    }
                }
            }
        }
    }

    Text {
        text: "REMOVE YOUR OWN SHORTCUTS WITH X. APP SHORTCUTS ARE SET UNDER DEFAULT APPS."
        color: Colors.muted
        font.family: page.mono
        font.pixelSize: 8
    }
}
