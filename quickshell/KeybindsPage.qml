import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 8

    readonly property string home: Quickshell.env("HOME")
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property string tool: home + "/studydesk/bin/keybinds"
    property var rows: []
    property var scratch: []
    property string searchText: ""
    readonly property var filteredRows: rows.filter(r =>
        (r.label + " " + r.keys + " " + r.rid).toLowerCase()
            .includes(searchText.trim().toLowerCase())
    )
    property string captureRid: ""
    property string message: ""
    property bool keyboardActive: false
    readonly property int conflicts: rows.filter(r => r.conflict).length

    function refresh() {
        if (!proc.running) proc.running = true
    }

    function keyName(key) {
        if (key >= Qt.Key_A && key <= Qt.Key_Z)
            return String.fromCharCode(key)
        if (key >= Qt.Key_0 && key <= Qt.Key_9)
            return String.fromCharCode(key)
        if (key >= Qt.Key_F1 && key <= Qt.Key_F12)
            return "F" + (key - Qt.Key_F1 + 1)

        const names = {}
        names[Qt.Key_Space] = "Space"
        names[Qt.Key_Return] = "Return"
        names[Qt.Key_Enter] = "Return"
        names[Qt.Key_Tab] = "Tab"
        names[Qt.Key_Left] = "left"
        names[Qt.Key_Right] = "right"
        names[Qt.Key_Up] = "up"
        names[Qt.Key_Down] = "down"
        names[Qt.Key_Escape] = "Escape"
        names[Qt.Key_Backspace] = "BackSpace"
        names[Qt.Key_Delete] = "Delete"
        names[Qt.Key_Home] = "Home"
        names[Qt.Key_End] = "End"
        names[Qt.Key_PageUp] = "Page_Up"
        names[Qt.Key_PageDown] = "Page_Down"
        names[Qt.Key_Comma] = "comma"
        names[Qt.Key_Period] = "period"
        names[Qt.Key_Minus] = "minus"
        names[Qt.Key_Equal] = "equal"
        names[Qt.Key_BracketLeft] = "bracketleft"
        names[Qt.Key_BracketRight] = "bracketright"
        names[Qt.Key_Slash] = "slash"
        names[Qt.Key_Backslash] = "backslash"
        names[Qt.Key_Semicolon] = "semicolon"
        names[Qt.Key_Apostrophe] = "apostrophe"
        names[Qt.Key_QuoteLeft] = "grave"
        return names[key] || ""
    }

    function hasConflict(keys, currentRid) {
        const wanted = keys.toLowerCase()
        return rows.some(r => r.rid !== currentRid && r.keys.toLowerCase() === wanted)
    }

    function saveCapturedKey(event, item) {
        if (captureRid === "" || captureRid !== item.rid) {
            event.accepted = false
            return
        }

        event.accepted = true

        if (event.key === Qt.Key_Escape || event.key === Qt.Key_Left) {
            captureRid = ""
            message = "CHANGE CANCELLED"
            event.accepted = false
            return
        }

        event.accepted = true

        if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_Meta,
             Qt.Key_Super_L, Qt.Key_Super_R].indexOf(event.key) >= 0)
            return

        const key = keyName(event.key)
        if (key === "") {
            message = "UNSUPPORTED KEY — TRY A LETTER, NUMBER, OR ARROW"
            return
        }

        const mods = []
        if (event.modifiers & Qt.MetaModifier) mods.push("SUPER")
        if (event.modifiers & Qt.ControlModifier) mods.push("CTRL")
        if (event.modifiers & Qt.ShiftModifier) mods.push("SHIFT")
        if (event.modifiers & Qt.AltModifier) mods.push("ALT")

        const combo = mods.concat([key]).join(" + ")
        if (hasConflict(combo, item.rid)) {
            message = combo.toUpperCase() + " IS ALREADY IN USE"
            return
        }

        Quickshell.execDetached([tool, "override", item.rid, combo])
        captureRid = ""
        message = "SAVED " + combo.toUpperCase() + " — APPLYING"
        later.start()
    }

    onVisibleChanged: {
        if (visible) refresh()
    }

    onKeyboardActiveChanged: {
        if (!keyboardActive) {
            captureRid = ""
        } else {
            Qt.callLater(() => keyList.forceActiveFocus())
        }
    }

    Component.onCompleted: refresh()

    Timer {
        id: later
        interval: 900
        onTriggered: page.refresh()
    }

    Process {
        id: proc
        command: [page.home + "/studydesk/bin/bindlist"]

        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length >= 5) {
                    page.scratch.push({
                        keys: p[0],
                        label: p[1],
                        source: p[2],
                        rid: p[3],
                        conflict: p[4] === "1"
                    })
                }
            }
        }

        onStarted: page.scratch = []

        onExited: {
            const score = r => r.conflict ? 0 : (r.source === "custom" ? 1 : 2)
            page.rows = page.scratch.slice().sort(
                (a, b) => (score(a) - score(b)) || a.keys.localeCompare(b.keys)
            )
        }
    }

    PageTitle {
        title: "Keybinds"
        note: page.rows.length + " SHORTCUTS  -  " + page.conflicts + " CONFLICTS"
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.minimumHeight: 38
        Layout.preferredHeight: 38
        Layout.maximumHeight: 38
        color: Qt.alpha(Colors.fg, 0.04)
        border.width: 1
        border.color: searchInput.activeFocus ? Colors.accent : Qt.alpha(Colors.fg, 0.25)

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text.length === 0
            text: "SEARCH SHORTCUTS..."
            color: Colors.muted
            font.family: page.mono
            font.pixelSize: 10
        }

        TextInput {
            id: searchInput
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            color: Colors.fg
            font.family: page.mono
            font.pixelSize: 10
            clip: true
            focus: false
            text: page.searchText
            onTextChanged: page.searchText = text
            onAccepted: {
                keyList.currentIndex = 0
                keyList.forceActiveFocus()
            }
        }
    }

    Text {
        visible: page.message !== ""
        Layout.fillWidth: true
        text: page.message
        color: page.message.indexOf("ALREADY IN USE") >= 0 ? Colors.alert : Colors.accent
        font.family: page.mono
        font.pixelSize: 9
        wrapMode: Text.Wrap
    }

    ListView {
        id: keyList
        Layout.fillWidth: true
        Layout.fillHeight: true
        focus: page.keyboardActive && page.captureRid === ""
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: event => {
            if (page.captureRid !== "")
                return

            if (event.key === Qt.Key_Slash) {
                searchInput.forceActiveFocus()
                event.accepted = true
            } else if (event.key === Qt.Key_Up) {
                if (count > 0)
                    currentIndex = Math.max(0, currentIndex - 1)
                Qt.callLater(() => keyList.positionViewAtIndex(keyList.currentIndex, ListView.Contain))
                event.accepted = true
            } else if (event.key === Qt.Key_Down) {
                if (count > 0)
                    currentIndex = Math.min(count - 1, currentIndex + 1)
                Qt.callLater(() => keyList.positionViewAtIndex(keyList.currentIndex, ListView.Contain))
                event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (currentItem) {
                    const selected = currentItem
                    page.message = "PRESS A KEY COMBINATION — ESC CANCELS"
                    page.captureRid = selected.modelData.rid
                    Qt.callLater(() => selected.forceActiveFocus())
                }
                event.accepted = true
            } else if (event.key === Qt.Key_Right) {
                event.accepted = true
            }
        }
        clip: true
        spacing: 3
        highlightFollowsCurrentItem: true
        highlight: Rectangle {
            color: Qt.alpha(Colors.accent, 0.12)
            border.width: 1
            border.color: Colors.accent
        }
        model: page.filteredRows

        delegate: Rectangle {
            id: row
            required property var modelData
            width: ListView.view.width
            height: 34
            color: "transparent"
            border.width: 1
            border.color: modelData.conflict ? Colors.alert : Qt.alpha(Colors.fg, 0.2)
            focus: page.captureRid === modelData.rid

            Keys.onPressed: event => page.saveCapturedKey(event, row.modelData)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 6
                spacing: 6

                Text {
                    Layout.preferredWidth: 132
                    Layout.minimumWidth: 95
                    elide: Text.ElideRight
                    text: row.modelData.keys.toUpperCase()
                    color: row.modelData.conflict ? Colors.alert : Colors.accent
                    font.family: page.mono
                    font.pixelSize: 9
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 50
                    elide: Text.ElideRight
                    text: row.modelData.label
                    color: Colors.fg
                    font.family: page.mono
                    font.pixelSize: 9
                }

                Text {
                    Layout.preferredWidth: 68
                    horizontalAlignment: Text.AlignRight
                    text: row.modelData.conflict
                          ? "[CONFLICT]"
                          : (row.modelData.source === "custom" ? "[CUSTOM]" : "[BUILT-IN]")
                    color: row.modelData.conflict
                           ? Colors.alert
                           : (row.modelData.source === "custom" ? Colors.accent : Colors.muted)
                    font.family: page.mono
                    font.pixelSize: 8
                }

                Rectangle {
                    visible: row.modelData.source === "builtin"
                    Layout.preferredWidth: 74
                    Layout.preferredHeight: 22
                    color: page.captureRid === row.modelData.rid ? Colors.accent : "transparent"
                    border.width: 1
                    border.color: Colors.accent

                    Text {
                        anchors.centerIn: parent
                        text: page.captureRid === row.modelData.rid ? "PRESS KEY" : "CONFIGURE"
                        color: page.captureRid === row.modelData.rid ? Colors.bg : Colors.accent
                        font.family: page.mono
                        font.pixelSize: 8
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            page.message = "PRESS A KEY COMBINATION — ESC CANCELS"
                            page.captureRid = row.modelData.rid
                            row.forceActiveFocus()
                        }
                    }
                }

                Rectangle {
                    visible: row.modelData.source === "builtin" &&
                             row.modelData.keys !== row.modelData.rid
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 22
                    color: "transparent"
                    border.width: 1
                    border.color: resetArea.containsMouse ? Colors.alert : Qt.alpha(Colors.fg, 0.4)

                    Text {
                        anchors.centerIn: parent
                        text: "RESET"
                        color: resetArea.containsMouse ? Colors.alert : Colors.muted
                        font.family: page.mono
                        font.pixelSize: 8
                    }

                    MouseArea {
                        id: resetArea
                        anchors.fill: parent
                        hoverEnabled: true

                        onClicked: {
                            if (page.hasConflict(row.modelData.rid, row.modelData.rid)) {
                                page.message = row.modelData.rid.toUpperCase() + " IS ALREADY IN USE"
                                return
                            }
                            Quickshell.execDetached([page.tool, "reset-override", row.modelData.rid])
                            page.captureRid = ""
                            page.message = "RESETTING TO DEFAULT — APPLYING"
                            later.start()
                        }
                    }
                }

                Rectangle {
                    visible: row.modelData.source === "custom"
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 22
                    color: "transparent"
                    border.width: 1
                    border.color: delArea.containsMouse ? Colors.alert : Qt.alpha(Colors.fg, 0.4)

                    Text {
                        anchors.centerIn: parent
                        text: "X"
                        color: delArea.containsMouse ? Colors.alert : Colors.muted
                        font.family: page.mono
                        font.pixelSize: 9
                    }

                    MouseArea {
                        id: delArea
                        anchors.fill: parent
                        hoverEnabled: true

                        onClicked: {
                            Quickshell.execDetached([page.tool, "remove", row.modelData.rid])
                            page.message = "REMOVING CUSTOM SHORTCUT"
                            later.start()
                        }
                    }
                }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        text: "SELECT CONFIGURE, THEN PRESS THE NEW COMBINATION. ESC CANCELS. RESET RESTORES A BUILT-IN KEY."
        color: Colors.muted
        font.family: page.mono
        font.pixelSize: 8
        wrapMode: Text.Wrap
    }
}
