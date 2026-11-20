import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: page
    spacing: 14

    readonly property var themes: [
        { key: "black", name: "Black", bg: "#0f0f11", surface: "#1d1d21", fg: "#e8e8ea", accent: "#f2f2f4" },
        { key: "light", name: "Light", bg: "#f6f8fb", surface: "#e3e8f0", fg: "#1b2330", accent: "#2563eb" },
        { key: "aura", name: "Aura", bg: "#0b1426", surface: "#17233f", fg: "#ece6d6", accent: "#e0b84f" },
        { key: "entertainment", name: "Entertainment", bg: "#1a0b1f", surface: "#35133f", fg: "#fbeee6", accent: "#ff7b3d" }
    ]

    Text {
        text: "Themes"
        color: Colors.fg
        font.pixelSize: 20
        font.bold: true
    }

    Text {
        text: "Choose how your desktop looks."
        color: Colors.muted
        font.pixelSize: 12
        Layout.bottomMargin: 6
    }

    GridLayout {
        columns: 2
        columnSpacing: 14
        rowSpacing: 14
        Layout.fillWidth: true

        Repeater {
            model: page.themes
            delegate: Rectangle {
                id: card
                required property var modelData
                readonly property bool active: Colors.accent.toString().toLowerCase() === modelData.accent.toLowerCase()

                Layout.fillWidth: true
                Layout.preferredHeight: 118
                radius: 12
                color: Colors.surface
                border.width: active ? 2 : 1
                border.color: active ? Colors.accent : Qt.alpha(Colors.fg, 0.12)

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 8
                        color: card.modelData.bg

                        Rectangle {
                            x: 8
                            y: 8
                            width: parent.width - 16
                            height: 12
                            radius: 6
                            color: card.modelData.surface

                            Rectangle {
                                x: 6
                                anchors.verticalCenter: parent.verticalCenter
                                width: 6
                                height: 6
                                radius: 3
                                color: card.modelData.accent
                            }
                        }

                        Rectangle {
                            x: 8
                            y: 30
                            width: parent.width * 0.5
                            height: 6
                            radius: 3
                            color: card.modelData.fg
                            opacity: 0.8
                        }

                        Rectangle {
                            x: 8
                            y: 42
                            width: parent.width * 0.3
                            height: 6
                            radius: 3
                            color: card.modelData.accent
                        }
                    }

                    Text {
                        text: card.modelData.name
                        color: Colors.fg
                        font.pixelSize: 13
                        font.bold: card.active
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/studydesk/bin/theme", card.modelData.key])
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}
