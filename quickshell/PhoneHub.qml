import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: hub
    spacing: 12

    property bool keyboardActive: false
    property string tab: "mirror"
    readonly property var tabs: [
        { k: "mirror", t: "MIRRORING" },
        { k: "recording", t: "RECORDING" }
    ]

    RowLayout {
        spacing: 8
        Repeater {
            model: hub.tabs
            delegate: Rectangle {
                id: tabBox
                required property var modelData
                readonly property bool sel: hub.tab === modelData.k
                Layout.preferredWidth: 130
                Layout.preferredHeight: 26
                color: sel ? Qt.alpha(Colors.accent, 0.12) : (tabArea.containsMouse ? Qt.alpha(Colors.accent, tabArea.pressed ? 0.16 : 0.06) : "transparent")
                Behavior on color { ColorAnimation { duration: 100 } }
                scale: tabArea.pressed ? 0.98 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
                border.width: 1
                border.color: sel ? Colors.accent : (tabArea.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.35))

                Rectangle {
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2
                    height: (tabArea.containsMouse && !tabBox.sel) ? parent.height - 8 : 0
                    color: Colors.accent
                    Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.round((parent.width - width) / 2) + ((tabArea.containsMouse && !tabBox.sel) ? 3 : 0)
                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    text: tabBox.modelData.t
                    color: (tabBox.sel || tabArea.containsMouse) ? Colors.accent : Colors.fg
                    Behavior on color { ColorAnimation { duration: 100 } }
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }

                MouseArea {
                    id: tabArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: hub.tab = tabBox.modelData.k
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        PhonePage { anchors.fill: parent; visible: hub.tab === "mirror"; keyboardActive: hub.keyboardActive && hub.tab === "mirror" }
        RecordingPage { anchors.fill: parent; visible: hub.tab === "recording"; keyboardActive: hub.keyboardActive && hub.tab === "recording" }
    }
}
