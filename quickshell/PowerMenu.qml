import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property bool open: false
    property int sel: 0
    property string confirm: ""
    signal closeRequested()

    visible: open
    color: "transparent"
    focusable: true
    exclusiveZone: 0
    implicitWidth: 320
    implicitHeight: 298
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "studydesk-power"
    anchors { top: true; left: true }
    margins {
        top: screen ? Math.round((screen.height - implicitHeight) / 2.4) : 0
        left: screen ? Math.round((screen.width - implicitWidth) / 2) : 0
    }

    readonly property var items: [
        { key: "lock", label: "LOCK", cmd: ["hyprlock"], danger: false },
        { key: "logout", label: "LOG OUT", cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"], danger: true },
        { key: "suspend", label: "SUSPEND", cmd: ["systemctl", "suspend"], danger: false },
        { key: "reboot", label: "RESTART", cmd: ["systemctl", "reboot"], danger: true },
        { key: "poweroff", label: "SHUT DOWN", cmd: ["systemctl", "poweroff"], danger: true },
        { key: "reload", label: "RELOAD DESKTOP", cmd: ["sh", "-c", "hyprctl reload >/dev/null 2>&1; pkill -9 -x qs; sleep 0.3; setsid -f qs -p \"$HOME/studydesk/quickshell\" >/dev/null 2>&1"], danger: false }
    ]
    readonly property var pending: items.find(x => x.key === confirm)

    function run(it) {
        win.closeRequested()
        Quickshell.execDetached(it.cmd)
    }

    function activate() {
        const it = win.items[win.sel]
        if (it.danger) win.confirm = it.key
        else win.run(it)
    }

    onVisibleChanged: {
        if (visible) {
            win.sel = 0
            win.confirm = ""
            Qt.callLater(() => scope.forceActiveFocus())
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
        border.width: 1
        border.color: win.confirm !== "" ? Colors.alert : Colors.accent

        FocusScope {
            id: scope
            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                event.accepted = true
                if (win.confirm !== "") {
                    if (event.key === Qt.Key_Y) win.run(win.pending)
                    else if (event.key === Qt.Key_N || event.key === Qt.Key_Escape) win.confirm = ""
                } else if (event.key === Qt.Key_Down) win.sel = Math.min(win.sel + 1, win.items.length - 1)
                else if (event.key === Qt.Key_Up) win.sel = Math.max(win.sel - 1, 0)
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) win.activate()
                else if (event.key === Qt.Key_Escape) win.closeRequested()
            }

            Text {
                x: 16
                y: 12
                text: win.confirm !== "" ? "CONFIRM" : "POWER"
                color: win.confirm !== "" ? Colors.alert : Colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                font.bold: true
            }

            Rectangle { x: 16; y: 34; width: parent.width - 32; height: 1; color: Qt.alpha(win.confirm !== "" ? Colors.alert : Colors.accent, 0.6) }
            Rectangle { x: 16; y: 30; width: 1; height: 9; color: Qt.alpha(win.confirm !== "" ? Colors.alert : Colors.accent, 0.6) }
            Rectangle { x: parent.width - 17; y: 30; width: 1; height: 9; color: Qt.alpha(win.confirm !== "" ? Colors.alert : Colors.accent, 0.6) }

            Column {
                x: 16
                y: 48
                width: parent.width - 32
                spacing: 4
                visible: win.confirm === ""

                Repeater {
                    model: win.items
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool on: index === win.sel
                        width: parent.width
                        height: 32
                        color: "transparent"
                        border.width: 1
                        border.color: on ? Colors.accent : "transparent"

                        Canvas {
                            anchors.fill: parent
                            anchors.margins: 1
                            visible: row.on
                            onVisibleChanged: requestPaint()
                            onWidthChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.reset()
                                const c = Colors.accent
                                ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.28)
                                ctx.lineWidth = 1
                                ctx.beginPath()
                                for (let x = -height; x < width; x += 6) { ctx.moveTo(x, height); ctx.lineTo(x + height, 0) }
                                ctx.stroke()
                            }
                        }

                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: (row.on ? "> " : "  ") + row.modelData.label
                            color: row.on ? Colors.accent : Colors.fg
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.sel = row.index
                            onClicked: { win.sel = row.index; win.activate() }
                        }
                    }
                }
            }

            Column {
                x: 16
                y: 60
                width: parent.width - 32
                spacing: 14
                visible: win.confirm !== ""

                Text {
                    text: win.pending ? win.pending.label + " NOW?" : ""
                    color: Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                    font.bold: true
                }
                Text {
                    text: "[Y] YES      [N] NO"
                    color: Colors.alert
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                }
                Text {
                    text: "SAVE YOUR WORK FIRST"
                    color: Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
            }

            Text {
                x: 16
                y: parent.height - 24
                text: win.confirm !== "" ? "Y CONFIRM    N OR ESC CANCEL" : "UP/DOWN SELECT    ENT OK    ESC CLOSE"
                color: Colors.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
            }
        }
    }
}
