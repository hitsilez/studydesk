import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 14

    property bool keyboardActive: false
    property int navIndex: 0

    function moveSelection(key) {
        if (hex.activeFocus) {
            if (key === Qt.Key_Left || key === Qt.Key_Right)
                return false

            hex.focus = false

            if (key === Qt.Key_Up)
                navIndex = 11
            else if (key === Qt.Key_Down)
                navIndex = 13
            else
                return false

            page.forceActiveFocus()
            return true
        }

        if (key === Qt.Key_Left && navIndex < 12)
            navIndex = Math.max(0, navIndex - 1)
        else if (key === Qt.Key_Right && navIndex < 12)
            navIndex = Math.min(11, navIndex + 1)
        else if (key === Qt.Key_Up) {
            if (navIndex === 12)
                navIndex = 11
            else if (navIndex === 13)
                navIndex = 12
            else
                navIndex = Math.max(0, navIndex - 6)
        } else if (key === Qt.Key_Down) {
            if (navIndex < 6)
                navIndex += 6
            else if (navIndex < 12)
                navIndex = 12
            else if (navIndex === 12)
                navIndex = 13
        } else {
            return false
        }

        return true
    }

    onNavIndexChanged: {
        if (keyboardActive && navIndex === 12)
            Qt.callLater(() => hex.forceActiveFocus())
    }

    Keys.priority: Keys.AfterItem
    Keys.onPressed: event => {
        if (!page.keyboardActive)
            return

        if ([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) {
            if (page.moveSelection(event.key))
                event.accepted = true
        } else if (event.key === Qt.Key_Return ||
                   event.key === Qt.Key_Enter ||
                   event.key === Qt.Key_Space) {
            if (page.navIndex < 12)
                page.apply(page.swatches[page.navIndex].hex)
            else if (page.navIndex === 12) {
                Qt.callLater(() => hex.forceActiveFocus())
            }
            else if (page.navIndex === 13)
                Quickshell.execDetached([page.tool, "reset"])

            event.accepted = true
        }
    }

    onKeyboardActiveChanged: {
        if (keyboardActive && visible)
            Qt.callLater(() => page.forceActiveFocus())
        else if (!keyboardActive) {
            hex.focus = false
            navIndex = 0
        }
    }

    readonly property string tool: Quickshell.env("HOME") + "/studydesk/bin/accent"
    readonly property var swatches: [
        { name: "GOLD", hex: "#e0b84f" }, { name: "ORANGE", hex: "#ff7b3d" },
        { name: "RED", hex: "#f7768e" }, { name: "PINK", hex: "#ff78bd" },
        { name: "PURPLE", hex: "#bb9af7" }, { name: "BLUE", hex: "#7aa2f7" },
        { name: "CYAN", hex: "#36d9ff" }, { name: "TEAL", hex: "#2ec4b6" },
        { name: "GREEN", hex: "#9ece6a" }, { name: "STEEL", hex: "#8fa3bf" },
        { name: "SAND", hex: "#d6b56d" }, { name: "WHITE", hex: "#f2f2f4" }
    ]

    function apply(hex) { Quickshell.execDetached([page.tool, hex]) }

    readonly property string saver: Quickshell.env("HOME") + "/studydesk/bin/savedcolors"
    property var saved: []
    property var scratch: []

    Process {
        id: savedProc
        command: [page.saver, "list"]
        stdout: SplitParser { onRead: data => { if (data.trim().length === 7) page.scratch.push(data.trim()) } }
        onStarted: page.scratch = []
        onExited: page.saved = page.scratch.slice()
    }

    Timer { id: savedTimer; interval: 500; onTriggered: { if (!savedProc.running) savedProc.running = true } }
    Component.onCompleted: savedProc.running = true
    onVisibleChanged: { if (visible && !savedProc.running) savedProc.running = true }

    PageTitle { title: "Colour palettes"; note: "Customization - accent colour for this theme" }

    GridLayout {
        columns: 6
        columnSpacing: 10
        rowSpacing: 12
        Layout.fillWidth: true

        Repeater {
            model: page.swatches
            delegate: Column {
                id: cell
                required property var modelData
                required property int index
                readonly property bool on: Colors.accent.toString().toLowerCase() === modelData.hex
                readonly property bool selected: page.keyboardActive && page.navIndex === index
                spacing: 4
                Layout.fillWidth: true

                Rectangle {
                    width: parent.width
                    height: 40
                    color: cell.modelData.hex
                    border.width: cell.selected ? 3 : (cell.on ? 2 : 1)
                    border.color: cell.selected ? Colors.accent : (cell.on ? Colors.fg : Qt.alpha(Colors.fg, 0.35))
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            page.navIndex = cell.index
                            page.apply(cell.modelData.hex)
                        }
                    }
                }

                Text {
                    text: cell.on ? "[" + cell.modelData.name + "]" : cell.modelData.name
                    color: cell.on ? Colors.accent : Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }
            }
        }
    }

    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.fg, 0.25) }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text { text: "CUSTOM"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }

        Rectangle {
            Layout.preferredWidth: 110
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: (hex.activeFocus || (page.keyboardActive && page.navIndex === 12)) ? 2 : 1
            border.color: (hex.activeFocus || (page.keyboardActive && page.navIndex === 12)) ? Colors.accent : Qt.alpha(Colors.fg, 0.5)

            TextInput {
                id: hex
                anchors.fill: parent
                anchors.margins: 6
                clip: true
                maximumLength: 7
                color: Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                cursorDelegate: Rectangle { width: 2; color: Colors.accent }
                validator: RegularExpressionValidator { regularExpression: /^#[0-9a-fA-F]{0,6}$/ }
                onActiveFocusChanged: {
                    if (activeFocus)
                        page.navIndex = 12
                }
                onAccepted: { if (text.length === 7) page.apply(text) }

                Text {
                    visible: hex.text.length === 0 && !hex.activeFocus
                    text: "#rrggbb"
                    color: Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }
            }
        }

        Text { text: "ENTER TO APPLY"; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }

        Rectangle {
            Layout.preferredWidth: 58
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: 1
            border.color: saveArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "SAVE"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea {
                id: saveArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    Quickshell.execDetached([page.saver, "add", hex.text.length === 7 ? hex.text : Colors.accent.toString()])
                    savedTimer.start()
                }
            }
        }
        Item { Layout.fillWidth: true }

        Rectangle {
            Layout.preferredWidth: 112
            Layout.preferredHeight: 26
            color: "transparent"
            border.width: (resetArea.containsMouse || (page.keyboardActive && page.navIndex === 13)) ? 2 : 1
            border.color: (resetArea.containsMouse || (page.keyboardActive && page.navIndex === 13)) ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "THEME DEFAULT"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea {
                id: resetArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    page.navIndex = 13
                    Quickshell.execDetached([page.tool, "reset"])
                }
            }
        }
    }

    Text {
        text: "SAVED COLOURS  -  CLICK TO USE, RIGHT CLICK TO REMOVE"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: page.saved

            delegate: Rectangle {
                required property string modelData
                readonly property bool on: Colors.accent.toString().toLowerCase() === modelData
                width: 34
                height: 26
                color: modelData
                border.width: on ? 2 : 1
                border.color: on ? Colors.fg : Qt.alpha(Colors.fg, 0.35)

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            Quickshell.execDetached([page.saver, "remove", modelData])
                            savedTimer.start()
                        } else page.apply(modelData)
                    }
                }
            }
        }

        Text {
            visible: page.saved.length === 0
            text: "NONE YET - TYPE A COLOUR OR PICK ONE, THEN PRESS SAVE"
            color: Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 9
        }
    }

    Item { Layout.fillHeight: true }

    Text {
        text: "EACH THEME REMEMBERS ITS OWN ACCENT"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
    }
}
