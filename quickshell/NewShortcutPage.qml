import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property string kind: "system"
    property int choice: -1
    property string cmdText: ""
    property string keys: ""
    property bool capturing: false
    property string conflict: ""
    property string message: ""
    readonly property string home: Quickshell.env("HOME")
    readonly property string tool: home + "/studydesk/bin/keybinds"
    readonly property string lister: home + "/studydesk/bin/bindlist"
    readonly property string ipc: "qs ipc -p $HOME/studydesk/quickshell call "

    readonly property var systemActions: [
        { label: "Open Settings", cmd: ipc + "settings toggle" },
        { label: "Wi-Fi settings", cmd: ipc + "settings page wifi" },
        { label: "Bluetooth settings", cmd: ipc + "settings page bluetooth" },
        { label: "Phone mirroring", cmd: ipc + "settings page phone" },
        { label: "Themes", cmd: ipc + "settings page themes" },
        { label: "Night light", cmd: ipc + "settings page nightlight" },
        { label: "Goals panel", cmd: ipc + "goals toggle" },
        { label: "App launcher", cmd: ipc + "launcher toggle" },
        { label: "Power menu", cmd: ipc + "power toggle" },
        { label: "Lock screen", cmd: "pidof hyprlock || hyprlock" }
    ]
    readonly property var appRoles: [
        { label: "Web browser", role: "browser" },
        { label: "Video player", role: "video" },
        { label: "Music player", role: "music" },
        { label: "File manager", role: "files" },
        { label: "PDF reader", role: "pdf" }
    ]
    readonly property var options: kind === "system" ? systemActions : (kind === "app" ? appRoles : [])
    readonly property bool ready: keys !== "" && conflict === "" && !chk.running && (kind === "command" ? cmdText.trim().length > 0 : choice >= 0)

    function keyName(key) {
        if (key >= Qt.Key_A && key <= Qt.Key_Z) return String.fromCharCode(key)
        if (key >= Qt.Key_0 && key <= Qt.Key_9) return String.fromCharCode(key)
        if (key >= Qt.Key_F1 && key <= Qt.Key_F12) return "F" + (key - Qt.Key_F1 + 1)
        const names = {}
        names[Qt.Key_Space] = "Space"
        names[Qt.Key_Return] = "Return"
        names[Qt.Key_Enter] = "Return"
        names[Qt.Key_Tab] = "Tab"
        names[Qt.Key_Left] = "left"
        names[Qt.Key_Right] = "right"
        names[Qt.Key_Up] = "up"
        names[Qt.Key_Down] = "down"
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

    function captureKey(event) {
        if (!capturing) { event.accepted = false; return }
        event.accepted = true
        if (event.key === Qt.Key_Escape) { capturing = false; message = "CANCELLED"; return }
        if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R].indexOf(event.key) >= 0) return
        const k = keyName(event.key)
        if (k === "") { message = "UNSUPPORTED KEY - TRY A LETTER, NUMBER OR ARROW"; return }
        const mods = []
        if (event.modifiers & Qt.MetaModifier) mods.push("SUPER")
        if (event.modifiers & Qt.ControlModifier) mods.push("CTRL")
        if (event.modifiers & Qt.ShiftModifier) mods.push("SHIFT")
        if (event.modifiers & Qt.AltModifier) mods.push("ALT")
        if (mods.length === 0) { message = "HOLD SUPER, CTRL, SHIFT OR ALT WITH THE KEY"; return }
        keys = mods.concat([k]).join(" + ")
        capturing = false
        message = ""
        check()
    }

    Process {
        id: chk
        stdout: SplitParser { onRead: data => page.conflict = data.trim() }
        onStarted: page.conflict = ""
    }
    function check() { chk.command = [lister, "check", keys]; chk.running = true }

    function save() {
        if (!ready) return
        if (kind === "app") Quickshell.execDetached([tool, "role", appRoles[choice].role, keys])
        else if (kind === "system") Quickshell.execDetached([tool, "add", keys, systemActions[choice].cmd])
        else Quickshell.execDetached([tool, "add", keys, cmdText.trim()])
        message = "SAVED " + keys.toUpperCase()
        keys = ""
        choice = -1
        cmdInput.text = ""
    }

    PageTitle { title: "New shortcut"; note: "Keybinds - add your own shortcut" }

    Text { text: "1  WHAT SHOULD IT DO?"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; font.bold: true }
    RowLayout {
        spacing: 8
        Repeater {
            model: [{ k: "system", t: "SYSTEM" }, { k: "app", t: "APP" }, { k: "command", t: "COMMAND" }]
            delegate: Rectangle {
                id: tab
                required property var modelData
                readonly property bool sel: page.kind === modelData.k
                Layout.preferredWidth: 96
                Layout.preferredHeight: 26
                color: sel ? Qt.alpha(Colors.accent, 0.12) : "transparent"
                border.width: 1
                border.color: sel ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
                Text { anchors.centerIn: parent; text: tab.modelData.t; color: tab.sel ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                MouseArea { anchors.fill: parent; onClicked: { page.kind = tab.modelData.k; page.choice = -1 } }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: page.kind === "system" ? "Open a Settings page, a panel, or lock the screen." : (page.kind === "app" ? "Open one of your default apps. You choose those in Default apps." : "Run any command you like, for example: kitty")
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    Flow {
        visible: page.kind !== "command"
        Layout.fillWidth: true
        Layout.preferredHeight: childrenRect.height
        spacing: 8
        Repeater {
            model: page.options
            delegate: Rectangle {
                id: opt
                required property var modelData
                required property int index
                readonly property bool sel: page.choice === index
                width: optLabel.implicitWidth + 24
                height: 26
                color: sel ? Qt.alpha(Colors.accent, 0.12) : "transparent"
                border.width: 1
                border.color: sel ? Colors.accent : (optArea.containsMouse ? Qt.alpha(Colors.fg, 0.7) : Qt.alpha(Colors.fg, 0.3))
                Text { id: optLabel; anchors.centerIn: parent; text: opt.modelData.label; color: opt.sel ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                MouseArea { id: optArea; anchors.fill: parent; hoverEnabled: true; onClicked: page.choice = opt.index }
            }
        }
    }

    Rectangle {
        visible: page.kind === "command"
        Layout.fillWidth: true
        Layout.preferredHeight: 32
        color: "transparent"
        border.width: 1
        border.color: cmdInput.activeFocus ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
        TextInput {
            id: cmdInput
            x: 10
            width: parent.width - 20
            anchors.verticalCenter: parent.verticalCenter
            clip: true
            color: Colors.fg
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
            onTextChanged: page.cmdText = text
            Text { visible: cmdInput.text.length === 0; text: "Type a command..."; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12 }
        }
    }

    Text { text: "2  WHICH KEYS?"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; font.bold: true }
    Rectangle {
        id: keybox
        Layout.fillWidth: true
        Layout.preferredHeight: 40
        color: page.capturing ? Qt.alpha(Colors.accent, 0.08) : "transparent"
        border.width: 1
        border.color: page.capturing ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
        focus: page.capturing
        Keys.onPressed: event => page.captureKey(event)
        Text {
            anchors.centerIn: parent
            text: page.capturing ? "PRESS THE KEYS NOW  (ESC CANCELS)" : (page.keys !== "" ? page.keys : "CLICK HERE, THEN PRESS THE KEYS")
            color: (page.keys !== "" && !page.capturing) ? Colors.accent : Colors.fg
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }
        MouseArea { anchors.fill: parent; onClicked: { page.capturing = true; keybox.forceActiveFocus() } }
    }
    Text {
        visible: page.conflict !== ""
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: page.keys.toUpperCase() + " IS ALREADY USED BY: " + page.conflict.toUpperCase()
        color: Colors.warn
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    RowLayout {
        spacing: 12
        Rectangle {
            Layout.preferredWidth: 150
            Layout.preferredHeight: 30
            color: "transparent"
            border.width: 1
            border.color: page.ready ? Colors.accent : Qt.alpha(Colors.fg, 0.3)
            Text { anchors.centerIn: parent; text: "SAVE SHORTCUT"; color: page.ready ? Colors.accent : Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { anchors.fill: parent; onClicked: page.save() }
        }
        Text { text: page.message; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "USE SUPER, CTRL, SHIFT OR ALT TOGETHER WITH A KEY. IF A COMBINATION NEVER APPEARS IN THE BOX, ANOTHER SHORTCUT ALREADY USES IT."
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 8
    }

    Item { Layout.fillHeight: true }
}
