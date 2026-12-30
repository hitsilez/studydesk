import QtQuick
import QtQuick.Layouts
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool radio: true
    property bool keyboardActive: false
    property int navIndex: 0
    property var networks: []
    property var scratch: []

    function refresh() {
        if (!radioProc.running) radioProc.running = true
        if (!scanProc.running) scanProc.running = true
    }

    onVisibleChanged: { if (visible) refresh() }

    function clampNavigation() {
        const maxIndex = radio ? networks.length + 1 : 1
        navIndex = Math.max(0, Math.min(maxIndex, navIndex))
    }

    onNetworksChanged: clampNavigation()
    onRadioChanged: clampNavigation()

    Timer { interval: 6000; running: page.visible; repeat: true; onTriggered: page.refresh() }

    Process {
        id: radioProc
        command: ["nmcli", "radio", "wifi"]
        stdout: SplitParser { onRead: data => page.radio = data.trim() === "enabled" }
    }

    Process {
        id: scanProc
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split(":")
                if (p.length < 4) return
                const ssid = p.slice(3).join(":").replace(/\\:/g, ":")
                if (ssid.length === 0) return
                page.scratch.push({ ssid: ssid, signal: parseInt(p[1]) || 0, secure: p[2].length > 0, active: p[0] === "*" })
            }
        }
        onStarted: page.scratch = []
        onExited: {
            const best = {}
            for (const n of page.scratch) {
                const o = best[n.ssid]
                if (!o || n.active || (!o.active && n.signal > o.signal)) best[n.ssid] = n
            }
            const list = Object.values(best)
            list.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
            page.networks = list
        }
    }

    Process { id: radioSet; onExited: page.refresh() }
    Process { id: rescanProc; command: ["nmcli", "device", "wifi", "rescan"]; onExited: page.refresh() }

    PageTitle { title: "Wi-Fi"; note: "Connections - wireless networks" }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: "WIRELESS RADIO"
            color: Colors.fg
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 20
            color: radioArea.containsMouse ? Qt.alpha(Colors.accent, 0.1) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            border.width: 1
            border.color: (page.keyboardActive && page.navIndex === 0) || radioArea.containsMouse || page.radio ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle { x: page.radio ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.radio ? Colors.accent : Colors.muted; Behavior on x { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } } }
            MouseArea {
                id: radioArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { page.navIndex = 0; radioSet.command = ["nmcli", "radio", "wifi", page.radio ? "off" : "on"]; radioSet.running = true }
            }
        }

        Text {
            text: page.radio ? "ON" : "OFF"
            color: page.radio ? Colors.accent : Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            Layout.preferredWidth: 24
        }

        Rectangle {
            readonly property bool ksel: page.keyboardActive && page.navIndex === 1
            Layout.preferredWidth: 68
            Layout.preferredHeight: 22
            color: rescanArea.containsMouse ? Qt.alpha(Colors.accent, rescanArea.pressed ? 0.16 : 0.08) : (ksel ? Qt.alpha(Colors.accent, 0.08) : "transparent")
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: rescanArea.pressed ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: ksel || rescanArea.containsMouse ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: rescanArea.containsMouse ? parent.height - 8 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: Math.round((parent.width - width) / 2) + (rescanArea.containsMouse ? 2 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                text: "RESCAN"
                color: (rescanArea.containsMouse || parent.ksel) ? Colors.accent : Colors.fg
                Behavior on color { ColorAnimation { duration: 100 } }
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
            }
            MouseArea { id: rescanArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { page.navIndex = 1; rescanProc.running = true } }
        }
    }

    Text {
        visible: !page.radio
        text: "WIRELESS RADIO IS OFF"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    WifiConnect { id: connector; onChanged: page.refresh() }

    Keys.priority: Keys.AfterItem
    onKeyboardActiveChanged: {
        if (keyboardActive && visible)
            Qt.callLater(() => page.forceActiveFocus())
    }

    Keys.onPressed: event => {
        if (!page.keyboardActive) return

        if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
            const maxIndex = page.radio ? page.networks.length + 1 : 1
            const direction = event.key === Qt.Key_Up ? -1 : 1
            page.navIndex = Math.max(0, Math.min(maxIndex, page.navIndex + direction))

            if (page.navIndex >= 2)
                networkList.currentIndex = page.navIndex - 2

            event.accepted = true
        } else if (event.key === Qt.Key_Return ||
                   event.key === Qt.Key_Enter ||
                   event.key === Qt.Key_Space) {
            if (page.navIndex === 0) {
                radioSet.command = ["nmcli", "radio", "wifi", page.radio ? "off" : "on"]
                radioSet.running = true
            } else if (page.navIndex === 1) {
                if (!rescanProc.running)
                    rescanProc.running = true
            } else {
                const index = page.navIndex - 2
                if (index >= 0 && index < page.networks.length) {
                    const n = page.networks[index]
                    connector.begin(n.ssid, n.secure, n.active)
                }
            }
            event.accepted = true
        }
    }

    ListView {
        id: networkList
        Layout.fillWidth: true
        Layout.fillHeight: true
        focus: false
        Component.onCompleted: if (count > 0) currentIndex = 0
        onCountChanged: {
            if (count === 0) currentIndex = -1
            else if (currentIndex < 0) currentIndex = 0
            else if (currentIndex >= count) currentIndex = count - 1
        }
        visible: page.radio
        clip: true
        spacing: 4
        model: page.networks

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 32
            color: (page.navIndex >= 2 && ListView.isCurrentItem) ? Qt.alpha(Colors.accent, 0.10) : (rowArea.containsMouse ? Qt.alpha(Colors.accent, rowArea.pressed ? 0.14 : 0.06) : "transparent")
            Behavior on color { ColorAnimation { duration: 100 } }
            border.width: 1
            border.color: (modelData.active || (page.navIndex >= 2 && ListView.isCurrentItem)) ? Colors.accent : (rowArea.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: (rowArea.containsMouse && !row.modelData.active) ? parent.height - 10 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }

            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    readonly property int lvl: row.modelData.signal >= 75 ? 4 : (row.modelData.signal >= 50 ? 3 : (row.modelData.signal >= 25 ? 2 : 1))
                    x: 10 + index * 6
                    y: 22 - height
                    width: 4
                    height: 5 + index * 3
                    color: index < lvl ? Colors.accent : "transparent"
                    border.width: 1
                    border.color: index < lvl ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
                }
            }

            Text {
                x: 44 + ((rowArea.containsMouse && !row.modelData.active) ? 3 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 170
                elide: Text.ElideRight
                text: row.modelData.ssid
                color: (row.modelData.active || rowArea.containsMouse) ? Colors.accent : Colors.fg
                Behavior on color { ColorAnimation { duration: 100 } }
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            Text {
                visible: row.modelData.active
                anchors.right: parent.right
                anchors.rightMargin: 34
                anchors.verticalCenter: parent.verticalCenter
                text: "[CONNECTED]"
                color: Colors.accent
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
            }

            Text {
                visible: row.modelData.secure
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf023"
                color: Colors.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            MouseArea {
                id: rowArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: row.modelData.active ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: {
                    page.navIndex = row.index + 2
                    networkList.currentIndex = row.index
                    connector.begin(row.modelData.ssid, row.modelData.secure, row.modelData.active)
                }
            }

            Rectangle {
                visible: row.modelData.active
                anchors.right: parent.right
                anchors.rightMargin: 104
                anchors.verticalCenter: parent.verticalCenter
                width: 56
                height: 18
                color: forgetArea.containsMouse ? Qt.alpha(Colors.alert, 0.14) : "transparent"
                Behavior on color { ColorAnimation { duration: 100 } }
                border.width: 1
                border.color: forgetArea.containsMouse ? Colors.alert : Qt.alpha(Colors.fg, 0.5)
                Text { anchors.centerIn: parent; text: "FORGET"; color: forgetArea.containsMouse ? Colors.alert : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
                MouseArea { id: forgetArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: connector.forget(row.modelData.ssid) }
            }
        }
    }
}
