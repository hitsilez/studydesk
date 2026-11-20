import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property bool open: false

    IpcHandler {
        target: "settings"
        function toggle() { root.open = !root.open }
    }

    property color bg: "#0f0f11"
    property color surface: "#1d1d21"
    property color fg: "#e8e8ea"
    property color muted: "#6e6e76"
    property color accent: "#f2f2f4"

    function applyColors(css) {
        const map = {}
        for (const line of css.split("\n")) {
            const m = line.match(/@define-color\s+(\w+)\s+(#[0-9a-fA-F]{6});/)
            if (m) map[m[1]] = m[2]
        }
        if (map.bg) root.bg = map.bg
        if (map.surface) root.surface = map.surface
        if (map.fg) root.fg = map.fg
        if (map.muted) root.muted = map.muted
        if (map.accent) root.accent = map.accent
    }

    FileView {
        id: colorFile
        path: Quickshell.env("HOME") + "/studydesk/waybar/colors.css"
        watchChanges: true
        onLoaded: root.applyColors(text())
        onFileChanged: reload()
    }

    onOpenChanged: { if (open) colorFile.reload() }

    PanelWindow {
        id: win
        visible: root.open
        color: "transparent"
        focusable: true
        exclusiveZone: 0
        implicitWidth: 420
        implicitHeight: 300
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            left: true
        }

        margins {
            top: screen ? Math.round((screen.height - implicitHeight) / 2) : 0
            left: screen ? Math.round((screen.width - implicitWidth) / 2) : 0
        }

        onVisibleChanged: { if (visible) Qt.callLater(() => scope.forceActiveFocus()) }

        Rectangle {
            anchors.fill: parent
            color: root.bg
            radius: 12
            border.color: root.surface
            border.width: 1

            FocusScope {
                id: scope
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: root.open = false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Text {
                        text: "Settings"
                        color: root.fg
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Text {
                        text: "Theme"
                        color: root.muted
                        font.pixelSize: 12
                    }

                    ThemeList {
                        Layout.fillWidth: true
                        fg: root.fg
                        surface: root.surface
                        muted: root.muted
                        accent: root.accent
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }
}
