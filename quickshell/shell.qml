import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property bool open: false
    property string page: "themes"
    Bar {}
    property bool powerOpen: false
    PowerMenu { open: root.powerOpen; onCloseRequested: root.powerOpen = false }
    IpcHandler { target: "power"; function toggle() { root.powerOpen = !root.powerOpen } }
    OSD {}
    NotificationPopups {}
    property bool launcherOpen: false
    Launcher { open: root.launcherOpen; onCloseRequested: root.launcherOpen = false }
    IpcHandler { target: "launcher"; function toggle() { root.launcherOpen = !root.launcherOpen } }

    IpcHandler {
        target: "settings"
        function toggle() { root.open = !root.open }
    }

    onOpenChanged: { if (open) Colors.reload() }

    PanelWindow {
        id: win
        visible: root.open
        color: "transparent"
        focusable: true
        exclusiveZone: 0
        implicitWidth: 720
        implicitHeight: 460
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
            color: Colors.bg
            radius: 2
            border.color: Colors.surface
            border.width: 1
            clip: true
            BlueprintGrid {
                anchors.fill: parent
                lineColor: Colors.fg
            }

            FocusScope {
                id: scope
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: root.open = false

                RowLayout {
                    anchors.fill: parent
                    spacing: 0

                    Sidebar {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 200
                        current: root.page
                        onPicked: key => root.page = key
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        WifiPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "wifi"
                        }

                        BluetoothPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "bluetooth"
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
                        }

                        KeybindsPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "keys"
                        }

                        WallpapersPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "wallpapers"
                        }

                        ThemesPage {
                            anchors.fill: parent
                            anchors.margins: 24
                            visible: root.page === "themes"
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
