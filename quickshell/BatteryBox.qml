import QtQuick
import Quickshell.Services.UPower

Rectangle {
    id: box
    readonly property var dev: UPower.displayDevice
    readonly property real raw: dev ? dev.percentage : 0
    readonly property int pct: Math.round(raw <= 1 ? raw * 100 : raw)
    readonly property bool charging: dev ? dev.state === UPowerDeviceState.Charging : false
    readonly property color tone: pct < 12 ? Colors.alert : (pct < 25 ? Colors.warn : Colors.accent)

    width: 124
    height: 26
    color: Colors.glass
    border.color: Qt.alpha(Colors.fg, 0.55)
    border.width: 1

    Text {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: box.pct >= 99 ? "FULL" : (box.charging ? "CHG" : "BAT")
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    Rectangle {
        x: 40
        y: 6
        width: 46
        height: 10
        color: "transparent"
        border.color: Qt.alpha(Colors.fg, 0.7)
        border.width: 1

        Rectangle {
            x: 1
            y: 1
            height: parent.height - 2
            width: (parent.width - 2) * box.pct / 100
            color: box.tone
        }
    }

    Repeater {
        model: 5
        delegate: Rectangle {
            required property int index
            x: 40 + index * 11
            y: 17
            width: 1
            height: 4
            color: Qt.alpha(Colors.fg, 0.5)
        }
    }

    Text {
        x: 92
        anchors.verticalCenter: parent.verticalCenter
        text: box.pct + "%"
        color: box.tone
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 12
        font.bold: true
    }
}
