import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: tabs
    property int wsId: 1
    property real maxWidth: 400
    property var wins: []
    readonly property int tabW: 92
    readonly property int gap: 6
    readonly property int fit: Math.max(1, Math.floor((maxWidth + gap) / (tabW + gap)))
    readonly property var shown: wins.length > fit ? wins.slice(0, fit - 1) : wins
    readonly property int extra: wins.length - shown.length
    readonly property string tool: Quickshell.env("HOME") + "/studydesk/bin/winctl"

    implicitWidth: row.width
    implicitHeight: 22

    function parse(raw) {
        let all = []
        try { all = JSON.parse(raw) } catch (e) { return }
        const list = all.filter(w => w.mapped && !w.hidden && w.workspace && w.workspace.id === tabs.wsId)
        list.sort((a, b) => a.address < b.address ? -1 : 1)
        tabs.wins = list
    }

    Process {
        id: proc
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector { onStreamFinished: tabs.parse(text) }
    }

    Timer {
        interval: 700
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: { if (!proc.running) proc.running = true }
    }

    Row {
        id: row
        spacing: tabs.gap

        Repeater {
            model: tabs.shown

            delegate: Rectangle {
                id: tab
                required property var modelData
                readonly property bool on: modelData.focusHistoryID === 0

                width: tabs.tabW
                height: 22
                color: Colors.glass
                border.width: 1
                border.color: on ? Colors.accent : (area.containsMouse ? Qt.alpha(Colors.fg, 0.8) : Qt.alpha(Colors.fg, 0.5))

                Canvas {
                    anchors.fill: parent
                    anchors.margins: 1
                    visible: tab.on
                    onVisibleChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        const c = Colors.accent
                        ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.3)
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        for (let x = -height; x < width; x += 6) { ctx.moveTo(x, height); ctx.lineTo(x + height, 0) }
                        ctx.stroke()
                    }
                }

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: (tab.modelData["class"] || "window").split(".").pop().toUpperCase()
                    color: tab.on ? Colors.accent : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                    font.bold: tab.on
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) Quickshell.execDetached([tabs.tool, "close", tab.modelData.address])
                        else Quickshell.execDetached([tabs.tool, "focus", tab.modelData.address])
                    }
                }
            }
        }

        Rectangle {
            visible: tabs.extra > 0
            width: 34
            height: 22
            color: Colors.glass
            border.width: 1
            border.color: Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "+" + tabs.extra; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
        }
    }
}
