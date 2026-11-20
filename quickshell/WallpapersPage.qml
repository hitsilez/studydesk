import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 14

    readonly property string home: Quickshell.env("HOME")
    property string theme: ""
    property string selected: ""
    property var files: []
    property var scratch: []
    readonly property string dir: home + "/studydesk/wallpapers/" + theme

    onThemeChanged: { if (theme.length > 0 && !listProc.running) listProc.running = true }

    FileView {
        id: themeFile
        path: page.home + "/studydesk/state/theme"
        watchChanges: true
        onLoaded: page.theme = text().trim()
        onFileChanged: reload()
    }

    FileView {
        id: wallFile
        path: page.theme.length > 0 ? page.home + "/studydesk/state/wall-" + page.theme : ""
        watchChanges: true
        onLoaded: page.selected = text().trim()
        onLoadFailed: page.selected = ""
        onFileChanged: reload()
    }

    Process {
        id: listProc
        command: ["sh", "-c", "ls -1 \"" + page.dir + "\" 2>/dev/null | grep -iE '\\.(png|jpe?g|webp)$'"]
        stdout: SplitParser { onRead: data => page.scratch.push(data.trim()) }
        onStarted: page.scratch = []
        onExited: page.files = page.scratch.slice()
    }

    Text {
        text: "Wallpapers"
        color: Colors.fg
        font.pixelSize: 20
        font.bold: true
    }

    Text {
        text: "Pictures for the " + page.theme.charAt(0).toUpperCase() + page.theme.slice(1) + " theme."
        color: Colors.muted
        font.pixelSize: 12
        Layout.bottomMargin: 6
    }

    GridLayout {
        columns: 3
        columnSpacing: 12
        rowSpacing: 12
        Layout.fillWidth: true

        Repeater {
            model: page.files
            delegate: Rectangle {
                id: card
                required property string modelData
                readonly property string full: page.dir + "/" + modelData
                readonly property bool chosen: page.selected.length > 0 ? page.selected === full : modelData === "default.png"

                Layout.fillWidth: true
                Layout.preferredHeight: 96
                radius: 10
                color: Colors.surface
                border.width: chosen ? 2 : 1
                border.color: chosen ? Colors.accent : Qt.alpha(Colors.fg, 0.12)

                Image {
                    anchors.fill: parent
                    anchors.margins: 5
                    source: "file://" + card.full
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 260
                    asynchronous: true
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        page.selected = card.full
                        Quickshell.execDetached([page.home + "/studydesk/bin/wallpaper", card.full])
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }

    Text {
        text: "Add your own pictures by copying them into " + page.dir
        color: Colors.muted
        font.pixelSize: 11
        wrapMode: Text.WrapAnywhere
        Layout.fillWidth: true
    }
}
