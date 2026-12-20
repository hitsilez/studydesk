import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property bool open: false
    property string page: "themes"
    property bool contentMode: false
    property bool dragged: false
    property real px: 0
    property real py: 0
    readonly property var order: ["wifi", "bluetooth", "phone", "recording", "themes", "wallpapers", "palettes", "topbar", "nightlight", "time", "apps", "keys", "newkey"]
    function step(d) { const i = order.indexOf(page); page = order[Math.max(0, Math.min(order.length - 1, i + d))] }
    BarSwitch {}
    NightLight {}
    property bool powerOpen: false
    PowerMenu { open: root.powerOpen; onCloseRequested: root.powerOpen = false }
    IpcHandler { target: "power"; function toggle() { root.powerOpen = !root.powerOpen } }
    OSD {}
    NotificationPopups {}
    property bool launcherOpen: false
    Launcher { open: root.launcherOpen; onCloseRequested: root.launcherOpen = false }
    IpcHandler { target: "launcher"; function toggle() { root.launcherOpen = !root.launcherOpen } }
    property bool goalsOpen: false
    GoalsPanel { open: root.goalsOpen; onCloseRequested: root.goalsOpen = false }
    IpcHandler { target: "goals"; function toggle() { root.goalsOpen = !root.goalsOpen } }

    IpcHandler {
        target: "settings"
        function toggle() { root.open = !root.open }
        function page(name: string): void { root.page = name; root.open = true }
    }

    onOpenChanged: { if (open) { root.contentMode = false; Colors.reload() } }

    // Move keyboard focus whenever navigation changes modes.
    onContentModeChanged: Qt.callLater(() => {
        if (root.contentMode)
            contentScope.forceActiveFocus()
        else
            scope.forceActiveFocus()
    })

    PanelWindow {
        id: win
        visible: root.open
        color: "transparent"
        focusable: true
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        mask: Region { item: panel }

        onVisibleChanged: { if (visible) Qt.callLater(() => scope.forceActiveFocus()) }

        Rectangle {
            id: panel
            width: 720
            height: 600
            x: root.dragged ? root.px : Math.round((win.width - width) / 2)
            y: root.dragged ? root.py : Math.round((win.height - height) / 2)
            color: Colors.bg
            radius: 2
            border.color: Colors.surface
            border.width: 1
            clip: true
            BlueprintGrid {
                anchors.fill: parent
                lineColor: Colors.fg
            }

            MouseArea {
                id: dragArea
                anchors.fill: parent
                property real sx: 0
                property real sy: 0
                property real ox: 0
                property real oy: 0
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
                onPressed: mouse => {
                    const p = dragArea.mapToItem(win.contentItem, mouse.x, mouse.y)
                    sx = p.x; sy = p.y
                    ox = panel.x; oy = panel.y
                }
                onPositionChanged: mouse => {
                    if (!pressed) return
                    const p = dragArea.mapToItem(win.contentItem, mouse.x, mouse.y)
                    root.dragged = true
                    root.px = Math.max(0, Math.min(win.width - panel.width, ox + p.x - sx))
                    root.py = Math.max(0, Math.min(win.height - panel.height, oy + p.y - sy))
                }
                onDoubleClicked: root.dragged = false
            }

            FocusScope {
                id: scope
                anchors.fill: parent
                focus: true
                Keys.priority: Keys.AfterItem
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        if (root.contentMode) root.contentMode = false
                        else root.open = false
                        event.accepted = true
                    } else if (root.contentMode && event.key === Qt.Key_Left) {
                        root.contentMode = false
                        event.accepted = true
                    } else if (!root.contentMode &&
                               (event.key === Qt.Key_Right ||
                                event.key === Qt.Key_Return ||
                                event.key === Qt.Key_Enter)) {
                        root.contentMode = true
                        event.accepted = true
                    } else if (!root.contentMode && event.key === Qt.Key_Up) {
                        root.step(-1)
                        event.accepted = true
                    } else if (!root.contentMode && event.key === Qt.Key_Down) {
                        root.step(1)
                        event.accepted = true
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    Sidebar {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 200
                        current: root.page
                        navFocus: !root.contentMode
                        onPicked: key => root.page = key
                    }

                    FocusScope {
                        id: contentScope
                        focus: root.contentMode
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        WifiPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "wifi"
                            keyboardActive: root.contentMode
                        }

                        BluetoothPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "bluetooth"
                            keyboardActive: root.contentMode
                        }

                        PhonePage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "phone"
                            keyboardActive: root.contentMode
                        }

                        TopBarPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "topbar"
                            keyboardActive: root.contentMode
                        }

                        NightLightPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "nightlight"
                            keyboardActive: root.contentMode
                        }

                        NewShortcutPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "newkey"
                            keyboardActive: root.contentMode
                        }

                        RecordingPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "recording"
                            keyboardActive: root.contentMode
                        }

                        TimePage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "time"
                        }

                        DefaultAppsPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "apps"
                        }

                        PalettesPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "palettes"
                            keyboardActive: root.contentMode && root.page === "palettes"
                        }

                        KeybindsPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "keys"
                            keyboardActive: root.contentMode && root.page === "keys"
                        }

                        WallpapersPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "wallpapers"
                            keyboardActive: root.contentMode && root.page === "wallpapers"
                        }

                        ThemesPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "themes"
                            keyboardActive: root.contentMode && root.page === "themes"
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: root.page !== "themes" && root.page !== "wallpapers" && root.page !== "wifi" && root.page !== "bluetooth" && root.page !== "apps" && root.page !== "time" && root.page !== "palettes" && root.page !== "keys"
                            text: "Coming soon"
                            color: Colors.muted
                            font.pixelSize: 14
                        }
                    }
                }
            }
        }
    }
}
