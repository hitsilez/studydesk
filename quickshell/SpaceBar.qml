import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: bar
    property bool glow: false
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 28
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 23
    color: "transparent"
    WlrLayershell.namespace: "studydesk-spacebar"

    readonly property var wsIds: {
        const a = [1, 2]
        for (const w of Hyprland.workspaces.values)
            if (w.id > 2 && a.indexOf(w.id) < 0) a.push(w.id)
        a.sort((x, y) => x - y)
        return a
    }
    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

    Process { id: go }
    function goTo(n) {
        go.command = ["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + n + " })"]
        go.running = true
    }

    Rectangle {
        x: 6
        y: 3
        height: 22
        width: row.width + 24
        color: Colors.glass
        border.width: 1
        border.color: Qt.alpha(Colors.fg, 0.4)

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 14
            Repeater {
                model: bar.wsIds
                delegate: Item {
                    id: ws
                    required property int modelData
                    readonly property bool on: modelData === bar.activeId
                    width: 14
                    height: 22
                    Rectangle {
                        id: star
                        anchors.centerIn: parent
                        width: ws.on ? 9 : 5
                        height: width
                        rotation: 45
                        color: ws.on ? Colors.accent : Colors.muted
                        SequentialAnimation on opacity {
                            running: bar.glow && ws.on
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.45; duration: 1600 }
                            NumberAnimation { to: 1.0; duration: 1600 }
                            onRunningChanged: if (!running) star.opacity = 1
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: bar.goTo(ws.modelData) }
                }
            }
        }
    }

    property bool h12: false
    FileView { path: Quickshell.env("HOME") + "/studydesk/state/clock12"; watchChanges: true; onLoaded: bar.h12 = text().trim() === "1"; onFileChanged: reload(); onLoadFailed: bar.h12 = false }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 3
        width: 96
        height: 22
        color: Colors.glass
        border.width: 1
        border.color: Qt.alpha(Colors.fg, 0.4)
        Text {
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, bar.h12 ? "hh:mm AP" : "HH:mm")
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14
            font.bold: true
        }
    }
    BatteryBox {
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 3
    }
    WifiBox {
        anchors.right: parent.right
        anchors.rightMargin: 146
        y: 3
    }
}
