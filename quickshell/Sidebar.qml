import QtQuick
import QtQuick.Layouts

Rectangle {
    id: bar
    property string current: "themes"
    signal picked(string key)

    color: Colors.sidebar
    implicitWidth: 200

    readonly property var groups: [
        { title: "Connections", items: [
            { key: "wifi", label: "Wi-Fi", icon: "\uf1eb" },
            { key: "bluetooth", label: "Bluetooth", icon: "\uf293" },
            { key: "phone", label: "Phone mirroring", icon: "\uf10b" } ] },
        { title: "Customization", items: [
            { key: "themes", label: "Themes", icon: "\uf1fc" },
            { key: "wallpapers", label: "Wallpapers", icon: "\uf03e" },
            { key: "palettes", label: "Colour palettes", icon: "\uf043" } ] },
        { title: "System", items: [
            { key: "time", label: "Time and date", icon: "\uf017" },
            { key: "apps", label: "Default apps", icon: "\uf009" } ] }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 2

        Text {
            text: "Settings"
            color: Colors.fg
            font.pixelSize: 18
            font.bold: true
            Layout.bottomMargin: 10
            Layout.leftMargin: 8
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
                    font.pixelSize: 11
                    Layout.topMargin: 10
                    Layout.leftMargin: 8
                }

                Repeater {
                    model: modelData.items
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 34
                        radius: 8
                        color: bar.current === modelData.key ? Colors.surface
                            : (hover.containsMouse ? Qt.alpha(Colors.surface, 0.5) : "transparent")

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            spacing: 12

                            Text {
                                width: 18
                                text: modelData.icon
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 15
                                horizontalAlignment: Text.AlignHCenter
                                color: bar.current === modelData.key ? Colors.accent : Colors.fg
                            }
                            Text {
                                text: modelData.label
                                font.pixelSize: 13
                                color: bar.current === modelData.key ? Colors.accent : Colors.fg
                            }
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: bar.picked(modelData.key)
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
