import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: list
    property color fg
    property color surface
    property color muted
    property color accent
    spacing: 6

    Repeater {
        model: ["black", "light", "aura", "entertainment"]
        delegate: Rectangle {
            required property string modelData
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            radius: 8
            color: mouse.containsMouse ? list.surface : "transparent"
            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 12
                text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                color: mouse.containsMouse ? list.accent : list.fg
                font.pixelSize: 14
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/studydesk/bin/theme", modelData])
            }
        }
    }
}
