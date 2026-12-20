import QtQuick
import QtQuick.Layouts

Rectangle {
    id: bar
    property string current: "themes"
    property bool navFocus: true
    signal picked(string key)

    color: "transparent"
    implicitWidth: 200

    readonly property var order: ["wifi", "bluetooth", "phone", "recording", "themes", "wallpapers", "palettes", "topbar", "nightlight", "time", "apps", "keys", "newkey"]
    readonly property var groups: [
        { title: "CONNECTIONS", items: [
            { key: "wifi", label: "Wi-Fi" },
            { key: "bluetooth", label: "Bluetooth" },
            { key: "phone", label: "Phone mirroring" },
            { key: "recording", label: "Recording" } ] },
        { title: "CUSTOMIZATION", items: [
            { key: "themes", label: "Themes" },
            { key: "wallpapers", label: "Wallpapers" },
            { key: "palettes", label: "Colour palettes" },
            { key: "topbar", label: "Top bar" },
            { key: "nightlight", label: "Night light" } ] },
        { title: "SYSTEM", items: [
            { key: "time", label: "Time and date" } ] },
        { title: "KEYBINDS", items: [
            { key: "apps", label: "Default apps" },
            { key: "keys", label: "Shortcuts" },
            { key: "newkey", label: "New shortcut" } ] }
    ]

    Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Qt.alpha(Colors.fg, 0.35) }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        anchors.rightMargin: 16
        spacing: 2

        Text {
            text: "SETTINGS"
            color: Colors.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 13
            font.bold: true
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 14
            Rectangle { y: 6; width: parent.width; height: 1; color: Qt.alpha(Colors.accent, 0.6) }
            Rectangle { y: 2; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }
            Rectangle { x: parent.width - 1; y: 2; width: 1; height: 9; color: Qt.alpha(Colors.accent, 0.6) }
        }

        Repeater {
            model: bar.groups
            delegate: ColumnLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: modelData.title
                    color: Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                    Layout.topMargin: 10
                    Layout.bottomMargin: 2
                }

                Repeater {
                    model: modelData.items
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property bool sel: bar.current === modelData.key
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28
                        color: row.sel ? "transparent" : Qt.alpha(Colors.accent, rowArea.containsMouse ? (rowArea.pressed ? 0.18 : 0.09) : 0)
                        Behavior on color { ColorAnimation { duration: 120 } }
                        scale: rowArea.pressed ? 0.98 : 1
                        Behavior on scale { NumberAnimation { duration: 80 } }
                        border.color: sel ? (bar.navFocus ? Colors.accent : Qt.alpha(Colors.accent, 0.45)) : "transparent"
                        border.width: 1

                        Rectangle {
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: 2
                            height: (rowArea.containsMouse && !row.sel) ? parent.height - 8 : 0
                            color: Colors.accent
                            Behavior on height { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        }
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
                                ctx.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.25)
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
                            x: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: ("0" + (bar.order.indexOf(row.modelData.key) + 1)).slice(-2)
                            color: row.sel ? Colors.accent : (rowArea.containsMouse ? Colors.fg : Colors.muted)
                            Behavior on color { ColorAnimation { duration: 120 } }
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                        }

                        Text {
                            x: 30 + ((rowArea.containsMouse && !row.sel) ? 3 : 0)
                            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.label
                            color: (row.sel || rowArea.containsMouse) ? Colors.accent : Colors.fg
                            Behavior on color { ColorAnimation { duration: 120 } }
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            anchors.fill: parent
                            id: rowArea
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bar.picked(row.modelData.key)
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
