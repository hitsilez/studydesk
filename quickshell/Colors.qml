pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property color bg: "#0f0f11"
    property color surface: "#1d1d21"
    property color fg: "#e8e8ea"
    property color muted: "#6e6e76"
    property color accent: "#f2f2f4"
    property color warn: "#e0af68"
    property color alert: "#f7768e"
    property real glassOpacity: 0.55
    readonly property color glass: Qt.alpha(root.bg, root.glassOpacity)
    property color sidebar: Qt.darker(root.surface, 1.15)

    function reload() { colorFile.reload() }

    function apply(css) {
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
        if (map.warn) root.warn = map.warn
        if (map.alert) root.alert = map.alert
        walsync.running = true
    }

    FileView {
        id: colorFile
        path: Quickshell.env("HOME") + "/studydesk/waybar/colors.css"
        watchChanges: true
        onLoaded: root.apply(text())
        onFileChanged: reload()
    }
    Process { id: walsync; command: [Quickshell.env("HOME") + "/studydesk/bin/walsync"] }
    IpcHandler { target: "colors"; function reload() { root.reload() } }
}
