import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: hub
    spacing: 12

    property bool keyboardActive: false
    property string tab: "apps"
    readonly property var tabs: [
        { k: "apps", t: "DEFAULT APPS" },
        { k: "keys", t: "SHORTCUTS" },
        { k: "new", t: "NEW SHORTCUT" }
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
                color: sel ? Qt.alpha(Colors.accent, 0.12) : (tabArea.containsMouse ? Qt.alpha(Colors.accent, 0.06) : "transparent")
                border.width: 1
                border.color: sel ? Colors.accent : (tabArea.containsMouse ? Qt.alpha(Colors.fg, 0.7) : Qt.alpha(Colors.fg, 0.35))
                Behavior on color { ColorAnimation { duration: 100 } }
                Text { anchors.centerIn: parent; text: tabBox.modelData.t; color: tabBox.sel ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                MouseArea { id: tabArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hub.tab = tabBox.modelData.k }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        DefaultAppsPage { anchors.fill: parent; visible: hub.tab === "apps" }
        KeybindsPage { anchors.fill: parent; visible: hub.tab === "keys"; keyboardActive: hub.keyboardActive && hub.tab === "keys" }
        NewShortcutPage { anchors.fill: parent; visible: hub.tab === "new"; keyboardActive: hub.keyboardActive && hub.tab === "new" }
    }
}
