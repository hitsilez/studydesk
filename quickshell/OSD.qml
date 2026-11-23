import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: osd
    property string kind: "volume"
    property int value: 0
    property bool muted: false
    property bool shown: false

    IpcHandler {
        target: "osd"
        function popup(kind: string, value: int, muted: bool): void {
            osd.kind = kind
            osd.value = value
            osd.muted = muted
            osd.shown = true
            hideTimer.restart()
        }
    }

    Timer { id: hideTimer; interval: 1400; onTriggered: osd.shown = false }

    PanelWindow {
        visible: osd.shown
        color: "transparent"
        exclusiveZone: 0
        implicitWidth: 300
        implicitHeight: 58
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "studydesk-osd"
        anchors { bottom: true }
        margins { bottom: 40 }

        Rectangle {
            anchors.fill: parent
            color: Colors.bg
            border.width: 1
            border.color: osd.muted ? Colors.muted : Colors.accent

            Text {
                x: 14
                y: 9
                text: osd.kind === "volume" ? "VOLUME" : "BRIGHTNESS"
                color: Colors.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 8
                text: osd.muted ? "[MUTED]" : osd.value + "%"
                color: osd.muted ? Colors.muted : Colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                font.bold: true
            }

            Rectangle {
                x: 14
                y: 28
                width: 272
                height: 12
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Colors.fg, 0.7)

                Rectangle {
                    x: 1
                    y: 1
                    height: 10
                    width: 270 * Math.max(0, Math.min(osd.value, 100)) / 100
                    color: osd.muted ? Colors.muted : Colors.accent
                }
            }

            Repeater {
                model: 11
                delegate: Rectangle {
                    required property int index
                    x: 14 + index * 27.1
                    y: 42
                    width: 1
                    height: 5
                    color: Qt.alpha(Colors.fg, 0.5)
                }
            }
        }
    }
}
