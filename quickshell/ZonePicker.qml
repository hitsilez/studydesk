import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: pick
    property string zone: ""
    property var zones: []
    property var scratch: []
    signal done()

    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 8

    readonly property var shown: {
        const q = search.text.toLowerCase().replace(/ /g, "_")
        return q === "" ? pick.zones : pick.zones.filter(z => z.toLowerCase().includes(q))
    }

    function choose(z) {
        if (zoneSet.running) return
        zoneSet.command = ["timedatectl", "set-timezone", z]
        zoneSet.running = true
    }

    onVisibleChanged: {
        if (visible) {
            search.text = ""
            if (zones.length === 0 && !zoneList.running) zoneList.running = true
            Qt.callLater(() => search.forceActiveFocus())
        }
    }

    Process {
        id: zoneList
        command: ["timedatectl", "list-timezones"]
        stdout: SplitParser { onRead: data => pick.scratch.push(data.trim()) }
        onStarted: pick.scratch = []
        onExited: pick.zones = pick.scratch.slice()
    }

    Process { id: zoneSet; onExited: { pick.done(); Quickshell.execDetached(["sh", "-c", "sleep 1; pkill -x qs; setsid -f qs -p $HOME/studydesk/quickshell >/dev/null 2>&1"]) } }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Rectangle {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: 1
            border.color: backArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "< BACK"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { id: backArea; anchors.fill: parent; hoverEnabled: true; onClicked: pick.done() }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: 1
            border.color: Colors.accent
            Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: ">"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13 }
            TextInput {
                id: search
                x: 24
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32
                clip: true
                color: Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
                cursorDelegate: Rectangle { width: 2; color: Colors.accent }
                onAccepted: { if (pick.shown.length > 0) pick.choose(pick.shown[0]) }
                Keys.onEscapePressed: pick.done()
            }
        }
    }

    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 2
        model: pick.shown

        delegate: Rectangle {
            id: row
            required property string modelData
            width: ListView.view.width
            height: 26
            color: "transparent"
            border.width: 1
            border.color: modelData === pick.zone ? Colors.accent : (zoneArea.containsMouse ? Qt.alpha(Colors.fg, 0.6) : "transparent")

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData
                color: row.modelData === pick.zone ? Colors.accent : Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
            }

            Text {
                visible: row.modelData === pick.zone
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "[ACTIVE]"
                color: Colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
            }

            MouseArea { id: zoneArea; anchors.fill: parent; hoverEnabled: true; onClicked: pick.choose(row.modelData) }
        }
    }
}
