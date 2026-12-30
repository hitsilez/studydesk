import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 12

    readonly property var themes: [
        { key: "black", name: "Black", bg: "#0f0f11", fg: "#e8e8ea", accent: "#f2f2f4" },
        { key: "light", name: "Light", bg: "#f6f8fb", fg: "#1b2330", accent: "#2563eb" },
        { key: "aura", name: "Aura", bg: "#0b1426", fg: "#ece6d6", accent: "#e0b84f" },
        { key: "entertainment", name: "Entertainment", bg: "#1a0b1f", fg: "#fbeee6", accent: "#ff7b3d" }
    ]
    property bool keyboardActive: false
    property string activeTheme: ""

    FileView {
        path: Quickshell.env("HOME") + "/studydesk/state/theme"
        watchChanges: true
        onLoaded: page.activeTheme = text().trim()
        onFileChanged: reload()
        onLoadFailed: page.activeTheme = "aura"
    }
    property int navIndex: 0

    function activateTheme(index) {
        if (index < 0 || index >= themes.length) return
        Quickshell.execDetached([Quickshell.env("HOME") + "/studydesk/bin/theme", themes[index].key])
    }

    onKeyboardActiveChanged: {
        if (keyboardActive && visible)
            Qt.callLater(() => page.forceActiveFocus())
    }

    Keys.priority: Keys.AfterItem
    Keys.onPressed: event => {
        if (!page.keyboardActive) return
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right ||
            event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
            let next = page.navIndex
            if (event.key === Qt.Key_Left) next--
            else if (event.key === Qt.Key_Right) next++
            else if (event.key === Qt.Key_Up) next -= 2
            else if (event.key === Qt.Key_Down) next += 2
            page.navIndex = Math.max(0, Math.min(page.themes.length - 1, next))
            event.accepted = true
        } else if (event.key === Qt.Key_Return ||
                   event.key === Qt.Key_Enter ||
                   event.key === Qt.Key_Space) {
            page.activateTheme(page.navIndex)
            event.accepted = true
        }
    }

    PageTitle { title: "Themes"; note: "Choose how your desktop looks." }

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
                required property int index
                readonly property bool active: page.activeTheme === modelData.key

                Layout.fillWidth: true
                Layout.preferredHeight: 112
                border.width: 1
                color: (page.keyboardActive && page.navIndex === index) || active ? Qt.alpha(Colors.accent, 0.10) : (hover.containsMouse ? Qt.alpha(Colors.accent, hover.pressed ? 0.14 : 0.06) : "transparent")
                Behavior on color { ColorAnimation { duration: 100 } }
                scale: hover.pressed ? 0.99 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
                border.color: (page.keyboardActive && page.navIndex === index) || active ? Colors.accent : (hover.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

                Rectangle {
                    x: 8
                    y: 8
                    width: parent.width - 16
                    height: parent.height - 34
                    color: card.modelData.bg
                    border.width: 1
                    border.color: Qt.alpha(card.modelData.fg, 0.35)

                    Rectangle { x: 6; y: 6; width: 12; height: 7; color: card.modelData.accent }
                    Rectangle { x: 22; y: 6; width: 12; height: 7; color: "transparent"; border.width: 1; border.color: Qt.alpha(card.modelData.fg, 0.6) }
                    Rectangle { x: parent.width / 2 - 14; y: 6; width: 28; height: 7; color: "transparent"; border.width: 1; border.color: card.modelData.accent }
                    Rectangle { x: parent.width - 38; y: 6; width: 14; height: 7; color: "transparent"; border.width: 1; border.color: Qt.alpha(card.modelData.fg, 0.6) }
                    Rectangle { x: parent.width - 22; y: 6; width: 16; height: 7; color: "transparent"; border.width: 1; border.color: Qt.alpha(card.modelData.fg, 0.6) }

                    Rectangle { x: 8; y: 26; width: parent.width * 0.55; height: 1; color: card.modelData.fg; opacity: 0.8 }
                    Rectangle { x: 8; y: 36; width: parent.width * 0.35; height: 1; color: card.modelData.accent }
                    Rectangle { x: 8; y: 46; width: parent.width * 0.45; height: 1; color: card.modelData.fg; opacity: 0.4 }
                }

                Text {
                    x: 8 + ((hover.containsMouse && !card.active) ? 3 : 0)
                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    y: parent.height - 22
                    text: ("0" + (card.index + 1)) + "  " + card.modelData.name.toUpperCase()
                    color: (card.active || hover.containsMouse) ? Colors.accent : Colors.fg
                    Behavior on color { ColorAnimation { duration: 100 } }
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                    font.bold: card.active
                }

                Text {
                    visible: card.active
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    y: parent.height - 21
                    text: "[ACTIVE]"
                    color: Colors.accent
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        page.navIndex = index
                        page.activateTheme(index)
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}
