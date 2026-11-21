import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 12

    readonly property string home: Quickshell.env("HOME")
    property string theme: ""
    property string selected: ""
    property var files: []
    property var scratch: []
    readonly property string dir: home + "/studydesk/wallpapers/" + theme

    onThemeChanged: { if (theme.length > 0 && !listProc.running) listProc.running = true }
    onVisibleChanged: { if (visible && theme.length > 0 && !listProc.running) listProc.running = true }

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

    PageTitle { title: "Wallpapers"; note: "Pictures for the " + page.theme.toUpperCase() + " theme" }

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
                color: "transparent"
                border.width: 1
                border.color: chosen ? Colors.accent : (hover.containsMouse ? Qt.alpha(Colors.fg, 0.7) : Qt.alpha(Colors.fg, 0.3))

                Image {
                    x: 5
                    y: 5
                    width: parent.width - 10
                    height: parent.height - 28
                    source: "file://" + card.full
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 260
                    asynchronous: true
                }

                Text {
                    x: 6
                    y: parent.height - 18
                    width: parent.width - 62
                    elide: Text.ElideRight
                    text: card.modelData.replace(/\.[^.]+$/, "").toUpperCase()
                    color: card.chosen ? Colors.accent : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }

                Text {
                    visible: card.chosen
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    y: parent.height - 18
                    text: "[ACTIVE]"
                    color: Colors.accent
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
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
        text: "ADD PICTURES BY COPYING THEM INTO " + page.dir
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
        wrapMode: Text.WrapAnywhere
        Layout.fillWidth: true
    }
}
