import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: bar
    property bool h12: false
    FileView { path: Quickshell.env("HOME") + "/studydesk/state/clock12"; watchChanges: true; onLoaded: bar.h12 = text().trim() === "1"; onFileChanged: reload(); onLoadFailed: bar.h12 = false }
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 28
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 23
    color: "transparent"
    WlrLayershell.namespace: "studydesk-bar"

    readonly property var wsIds: {
        const a = [1, 2]
        for (const w of Hyprland.workspaces.values)
            if (w.id > 2 && a.indexOf(w.id) < 0) a.push(w.id)
        a.sort((x, y) => x - y)
        return a
    }
    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: wsRow
        x: 14
        y: 3
        spacing: 6

        Repeater {
            model: bar.wsIds
            delegate: Rectangle {
                required property int modelData
                readonly property bool active: modelData === bar.activeId
                width: 22
                height: 22
                color: active ? Colors.accent : Colors.glass
                border.color: active ? Colors.accent : Qt.alpha(Colors.fg, 0.55)
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: parent.modelData
                    color: parent.active ? Colors.bg : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                    font.bold: parent.active
                }
            }
        }
    }

    Rectangle {
        id: clockBox
        anchors.horizontalCenter: parent.horizontalCenter
        y: 3
        width: 96
        height: 22
        color: Colors.glass
        border.color: Colors.accent
        border.width: 1

        Rectangle { x: -6; y: 10; width: 6; height: 1; color: Colors.accent }
        Rectangle { x: clockBox.width; y: 10; width: 6; height: 1; color: Colors.accent }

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
    WindowTabs {
        x: wsRow.x + wsRow.width + 12
        y: 3
        wsId: bar.activeId
        maxWidth: bar.width / 2 - 48 - 12 - x
    }
}
