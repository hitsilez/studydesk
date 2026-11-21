import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property bool open: false
    signal closeRequested()

    visible: open
    color: "transparent"
    focusable: true
    exclusiveZone: 0
    implicitWidth: 520
    implicitHeight: 360
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "studydesk-launcher"

    anchors {
        top: true
        left: true
    }

    margins {
        top: screen ? Math.round((screen.height - implicitHeight) / 3) : 0
        left: screen ? Math.round((screen.width - implicitWidth) / 2) : 0
    }

    readonly property var results: {
        const q = input.text.toLowerCase()
        const out = []
        for (const e of DesktopEntries.applications.values) {
            if (e.noDisplay) continue
            if (q === "" || e.name.toLowerCase().includes(q)) out.push(e)
        }
        out.sort((a, b) => {
            const sa = a.name.toLowerCase().startsWith(q) ? 0 : 1
            const sb = b.name.toLowerCase().startsWith(q) ? 0 : 1
            return (sa - sb) || a.name.localeCompare(b.name)
        })
        return out
    }

    function launch() {
        const e = win.results[list.currentIndex]
        if (e) {
            e.execute()
            win.closeRequested()
        }
    }

    onVisibleChanged: {
        if (visible) {
            input.text = ""
            list.currentIndex = 0
            Qt.callLater(() => input.forceActiveFocus())
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
        border.color: Colors.accent
        border.width: 1

        Text {
            x: 16
            y: 12
            text: "LAUNCHER"
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.bold: true
        }

        Rectangle { x: 16; y: 34; width: parent.width - 32; height: 1; color: Qt.alpha(Colors.accent, 0.6) }
        Rectangle { x: 16; y: 30; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }
        Rectangle { x: parent.width - 17; y: 30; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }

        Text {
            x: 16
            y: 46
            text: ">"
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
        }

        TextInput {
            id: input
            x: 36
            y: 46
            width: parent.width - 52
            color: Colors.fg
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
            cursorDelegate: Rectangle { width: 2; color: Colors.accent }
            onTextChanged: list.currentIndex = 0

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down) {
                    list.currentIndex = Math.min(list.currentIndex + 1, win.results.length - 1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Up) {
                    list.currentIndex = Math.max(list.currentIndex - 1, 0)
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    win.launch()
                    event.accepted = true
                } else if (event.key === Qt.Key_Escape) {
                    win.closeRequested()
                    event.accepted = true
                }
            }
        }

        Rectangle { x: 16; y: 74; width: parent.width - 32; height: 1; color: Qt.alpha(Colors.fg, 0.3) }

        ListView {
            id: list
            x: 16
            y: 80
            width: parent.width - 32
            height: 224
            clip: true
            interactive: false
            model: win.results
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property bool sel: index === list.currentIndex

                width: list.width
                height: 28
                color: "transparent"
                border.color: sel ? Colors.accent : "transparent"
                border.width: 1

                Canvas {
                    anchors.fill: parent
                    anchors.margins: 1
                    visible: row.sel
                    onVisibleChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        const c = Colors.accent
                        ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.28)
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        for (let x = -height; x < width; x += 6) {
                            ctx.moveTo(x, height)
                            ctx.lineTo(x + height, 0)
                        }
                        ctx.stroke()
                    }
                }

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 70
                    elide: Text.ElideRight
                    text: (row.sel ? "> " : "  ") + row.modelData.name
                    color: row.sel ? Colors.accent : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                }

                Rectangle {
                    visible: row.sel
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    height: 16
                    color: Colors.bg
                    border.color: Colors.accent
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "ENT"
                        color: Colors.accent
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                    }
                }

                Rectangle { x: 0; y: parent.height - 1; width: parent.width; height: 1; color: Qt.alpha(Colors.fg, 0.1) }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: list.currentIndex = row.index
                    onClicked: win.launch()
                }
            }
        }

        Text {
            x: 16
            y: parent.height - 26
            text: "UP/DOWN SELECT    ENT OPEN    ESC CLOSE"
            color: Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 9
        }
    }
}
