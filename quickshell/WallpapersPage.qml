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
    property bool keyboardActive: false
    property int navIndex: 0

    function activateWallpaper(index) {
        if (index < 0 || index >= files.length) return
        const filename = files[index]
        const fullPath = dir + "/" + filename
        selected = fullPath
        Quickshell.execDetached([home + "/studydesk/bin/wallpaper", fullPath])
    }

    function ensureSelectedVisible() {
        const item = wallpaperRepeater.itemAt(navIndex)
        if (!item) return
        const itemY = item.mapToItem(flick.contentItem, 0, 0).y
        if (itemY < flick.contentY)
            flick.contentY = itemY
        else if (itemY + item.height > flick.contentY + flick.height)
            flick.contentY = itemY + item.height - flick.height
    }

    function moveSelection(key) {
        if (files.length === 0) return
        let next = navIndex
        if (key === Qt.Key_Left) next--
        else if (key === Qt.Key_Right) next++
        else if (key === Qt.Key_Up) next -= 3
        else if (key === Qt.Key_Down) next += 3
        navIndex = Math.max(0, Math.min(files.length - 1, next))
        Qt.callLater(() => ensureSelectedVisible())
    }

    onFilesChanged: navIndex = Math.min(navIndex, Math.max(0, files.length - 1))

    onKeyboardActiveChanged: {
        if (keyboardActive && visible)
            Qt.callLater(() => page.forceActiveFocus())
    }

    Keys.priority: Keys.AfterItem
    Keys.onPressed: event => {
        if (!page.keyboardActive) return
        if ([Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) {
            page.moveSelection(event.key)
            event.accepted = true
        } else if (event.key === Qt.Key_Return ||
                   event.key === Qt.Key_Enter ||
                   event.key === Qt.Key_Space) {
            page.activateWallpaper(page.navIndex)
            event.accepted = true
        }
    }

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

    Flickable {
        id: flick
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        contentWidth: width
        contentHeight: grid.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

    GridLayout {
        id: grid
        width: parent.width
        columns: 3
        columnSpacing: 12
        rowSpacing: 12

        Repeater {
            id: wallpaperRepeater
            model: page.files
            delegate: Rectangle {
                id: card
                required property string modelData
                required property int index
                readonly property string full: page.dir + "/" + modelData
                readonly property bool chosen: page.selected.length > 0 ? page.selected === full : modelData === "default.png"

                Layout.fillWidth: true
                Layout.preferredHeight: 96
                color: (page.keyboardActive && page.navIndex === index) || chosen ? Qt.alpha(Colors.accent, 0.10) : (hover.containsMouse ? Qt.alpha(Colors.accent, hover.pressed ? 0.14 : 0.06) : "transparent")
                Behavior on color { ColorAnimation { duration: 100 } }
                scale: hover.pressed ? 0.99 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
                border.width: 1
                border.color: (page.keyboardActive && page.navIndex === index) || chosen ? Colors.accent : (hover.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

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
                    x: 6 + ((hover.containsMouse && !card.chosen) ? 3 : 0)
                    Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    y: parent.height - 18
                    width: parent.width - 62
                    elide: Text.ElideRight
                    text: card.modelData.replace(/\.[^.]+$/, "").toUpperCase()
                    color: (card.chosen || hover.containsMouse) ? Colors.accent : Colors.fg
                    Behavior on color { ColorAnimation { duration: 100 } }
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
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        page.navIndex = index
                        page.activateWallpaper(index)
                    }
                }
            }
        }
    }
    }

    Text {
        text: "ADD PICTURES BY COPYING THEM INTO " + page.dir
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
        wrapMode: Text.WrapAnywhere
        Layout.fillWidth: true
    }
}
