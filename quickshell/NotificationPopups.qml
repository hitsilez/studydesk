import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    NotificationServer {
        id: server
        bodySupported: true
        onNotification: n => { n.tracked = true }
    }

    PanelWindow {
        visible: server.trackedNotifications.values.length > 0
        color: "transparent"
        exclusiveZone: 0
        implicitWidth: 340
        implicitHeight: col.implicitHeight
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "studydesk-notifications"

        anchors { top: true; right: true }
        margins { top: 4; right: 6 }

        Column {
            id: col
            width: parent.width
            spacing: 6

            Repeater {
                model: server.trackedNotifications

                delegate: Rectangle {
                    id: card
                    required property var modelData
                    readonly property bool crit: modelData.urgency === NotificationUrgency.Critical
                    readonly property color tone: crit ? Colors.alert : Colors.accent
                    readonly property int life: modelData.expireTimeout > 0 ? Math.round(modelData.expireTimeout * 1000) : (crit ? 0 : 6000)

                    width: col.width
                    height: inner.implicitHeight + 22
                    color: Colors.bg
                    border.width: 1
                    border.color: tone

                    ColumnLayout {
                        id: inner
                        x: 12
                        y: 9
                        width: parent.width - 24
                        spacing: 4

                        Text {
                            text: (card.modelData.appName || "NOTICE").toUpperCase()
                            color: card.tone
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 9
                            font.bold: true
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 7
                            Rectangle { y: 3; width: parent.width; height: 1; color: Qt.alpha(card.tone, 0.6) }
                            Rectangle { y: 0; width: 1; height: 7; color: Qt.alpha(card.tone, 0.6) }
                            Rectangle { x: parent.width - 1; y: 0; width: 1; height: 7; color: Qt.alpha(card.tone, 0.6) }
                        }

                        Text {
                            text: card.modelData.summary
                            color: Colors.fg
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            font.bold: true
                            wrapMode: Text.Wrap
                            textFormat: Text.PlainText
                            Layout.fillWidth: true
                        }

                        Text {
                            visible: text.length > 0
                            text: card.modelData.body
                            color: Colors.muted
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        visible: card.life > 0
                        y: parent.height - 2
                        height: 2
                        color: card.tone
                        width: parent.width
                        NumberAnimation on width { from: card.width; to: 0; duration: card.life > 0 ? card.life : 1; running: card.life > 0 }
                    }

                    Timer { interval: card.life > 0 ? card.life : 1; running: card.life > 0; onTriggered: card.modelData.expire() }
                    MouseArea { anchors.fill: parent; onClicked: card.modelData.dismiss() }
                }
            }
        }
    }
}
