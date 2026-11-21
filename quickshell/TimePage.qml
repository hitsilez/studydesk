import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 12

    readonly property string stateFile: Quickshell.env("HOME") + "/studydesk/state/clock12"
    property bool h12: false
    property string zone: ""
    property bool synced: false
    property bool picking: false

    SystemClock { id: clk; precision: SystemClock.Seconds }

    FileView {
        path: page.stateFile
        watchChanges: true
        onLoaded: page.h12 = text().trim() === "1"
        onFileChanged: reload()
        onLoadFailed: page.h12 = false
    }

    Process {
        id: info
        command: ["sh", "-c", "echo \"$(timedatectl show -p Timezone --value)|$(timedatectl show -p NTPSynchronized --value)\""]
        stdout: SplitParser {
            onRead: data => {
                const p = data.trim().split("|")
                page.zone = p[0] || ""
                page.synced = p[1] === "yes"
            }
        }
    }

    Process { id: save }

    onVisibleChanged: { if (visible) { page.picking = false; if (!info.running) info.running = true } }

    PageTitle {
        title: page.picking ? "Select time zone" : "Time and date"
        note: page.picking ? "Type to search - click to choose" : "System - clock and calendar"
    }

    ColumnLayout {
        visible: !page.picking
        Layout.fillWidth: true
        spacing: 12

        Text {
            text: Qt.formatDateTime(clk.date, page.h12 ? "hh:mm:ss AP" : "HH:mm:ss")
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 34
            font.bold: true
        }

        Text {
            text: Qt.formatDateTime(clk.date, "dddd, d MMMM yyyy").toUpperCase()
            color: Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            Layout.bottomMargin: 8
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.fg, 0.25) }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Text { text: "TIME ZONE"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.fillWidth: true }
            Text { text: page.zone.toUpperCase(); color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
            Rectangle {
                Layout.preferredWidth: 68
                Layout.preferredHeight: 20
                color: "transparent"
                border.width: 1
                border.color: changeArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
                Text { anchors.centerIn: parent; text: "CHANGE"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                MouseArea { id: changeArea; anchors.fill: parent; hoverEnabled: true; onClicked: page.picking = true }
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.fg, 0.25) }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "AUTOMATIC SYNC"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.fillWidth: true }
            Text {
                text: page.synced ? "[SYNCHRONIZED]" : "[NOT SYNCHRONIZED]"
                color: page.synced ? Colors.accent : Colors.warn
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.fg, 0.25) }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Text { text: "CLOCK FORMAT"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.fillWidth: true }
            Text { text: page.h12 ? "12H" : "24H"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 20
                color: "transparent"
                border.width: 1
                border.color: page.h12 ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
                Rectangle { x: page.h12 ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.h12 ? Colors.accent : Colors.muted }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        page.h12 = !page.h12
                        save.command = ["sh", "-c", "echo " + (page.h12 ? 1 : 0) + " > \"" + page.stateFile + "\""]
                        save.running = true
                    }
                }
            }
        }
    }

    ZonePicker {
        visible: page.picking
        zone: page.zone
        onDone: { page.picking = false; if (!info.running) info.running = true }
    }

    Item { visible: !page.picking; Layout.fillHeight: true }
}
