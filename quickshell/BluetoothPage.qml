import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    readonly property string bin: Quickshell.env("HOME") + "/studydesk/bin"
    property bool powered: true
    property bool keyboardActive: false
    property bool scanning: false
    property string status: ""
    property string actName: ""
    property var devices: []
    property var scratch: []
    property bool discoverable: false
    function setDiscoverable(on) {
        discSet.command = ["sh", "-c", on ? "bluetoothctl pairable on; bluetoothctl discoverable on" : "bluetoothctl discoverable off"]
        discSet.running = true
        page.discoverable = on
    }
    Process { id: discSet; onExited: discProc.running = true }
    Process {
        id: discProc
        command: ["sh", "-c", "bluetoothctl show | grep -i Discoverable:"]
        stdout: SplitParser { onRead: data => page.discoverable = data.indexOf("yes") >= 0 }
    }
    Timer { interval: 3000; running: page.visible; repeat: true; onTriggered: { if (!discProc.running) discProc.running = true } }

    function refresh() {
        if (!powerProc.running) powerProc.running = true
        if (!listProc.running) listProc.running = true
    }

    function act(mac, name, paired, connected) {
        if (actProc.running) return
        if (scanProc.running) scanProc.running = false
        const cmd = connected ? "bluetoothctl disconnect " + mac
            : (paired ? "bluetoothctl connect " + mac
            : page.bin + "/btpair " + mac)
        page.actName = name
        page.status = (connected ? "DISCONNECTING " : "CONNECTING TO ") + name.toUpperCase() + " ..."
        actProc.command = ["sh", "-c", cmd]
        actProc.running = true
    }

    onVisibleChanged: { if (visible) refresh() }
    Timer { interval: 3000; running: page.visible; repeat: true; onTriggered: page.refresh() }

    Process {
        id: powerProc
        command: ["sh", "-c", "bluetoothctl show | grep -q 'Powered: yes' && echo on || echo off"]
        stdout: SplitParser { onRead: data => page.powered = data.trim() === "on" }
    }
    Process { id: powerSet; onExited: page.refresh() }

    Process {
        id: listProc
        command: [page.bin + "/btlist"]
        stdout: SplitParser {
            onRead: data => {
                const p = data.split("|")
                if (p.length < 4) return
                page.scratch.push({ mac: p[0], paired: p[1] === "1", connected: p[2] === "1", name: p.slice(3).join("|") })
            }
        }
        onStarted: page.scratch = []
        onExited: {
            const list = page.scratch.slice()
            list.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
            page.devices = list
        }
    }

    Process {
        id: actProc
        onExited: code => {
            page.status = (code === 0 ? "DONE - " : "FAILED - ") + page.actName.toUpperCase()
            page.refresh()
        }
    }

    Process {
        id: scanProc
        command: [page.bin + "/btscan"]
        onStarted: page.scanning = true
        onExited: { page.scanning = false; page.refresh() }
    }

    PageTitle { title: "Bluetooth"; note: "Connections - wireless devices" }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: "BLUETOOTH RADIO"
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
            border.color: (page.powered || radioArea.containsMouse) ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle { x: page.powered ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.powered ? Colors.accent : Colors.muted; Behavior on x { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } } }
            MouseArea {
                id: radioArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { powerSet.command = ["bluetoothctl", "power", page.powered ? "off" : "on"]; powerSet.running = true }
            }
        }

        Text {
            text: page.powered ? "ON" : "OFF"
            color: page.powered ? Colors.accent : Colors.muted
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            Layout.preferredWidth: 24
        }

        Rectangle {
            Layout.preferredWidth: 68
            Layout.preferredHeight: 22
            color: (page.scanning || scanArea.containsMouse) ? Qt.alpha(Colors.accent, scanArea.pressed ? 0.16 : 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            scale: scanArea.pressed ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
            border.width: 1
            border.color: scanArea.containsMouse || page.scanning ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: (scanArea.containsMouse && !page.scanning) ? parent.height - 8 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: Math.round((parent.width - width) / 2) + ((scanArea.containsMouse && !page.scanning) ? 2 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                text: page.scanning ? "SCANNING" : "SCAN"
                color: (scanArea.containsMouse || page.scanning) ? Colors.accent : Colors.fg
                Behavior on color { ColorAnimation { duration: 100 } }
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
            }
            MouseArea { id: scanArea; anchors.fill: parent; hoverEnabled: true; cursorShape: page.powered ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: { if (page.powered && !scanProc.running) scanProc.running = true } }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        Text { text: "VISIBLE TO OTHER DEVICES"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.fillWidth: true }
        Rectangle {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 20
            color: discArea.containsMouse ? Qt.alpha(Colors.accent, 0.1) : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
            border.width: 1
            border.color: (page.discoverable || discArea.containsMouse) ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
            Rectangle { x: page.discoverable ? parent.width - width - 3 : 3; y: 3; width: 14; height: 14; color: page.discoverable ? Colors.accent : Colors.muted; Behavior on x { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } } }
            MouseArea { id: discArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: page.setDiscoverable(!page.discoverable) }
        }
        Text { text: page.discoverable ? "ON" : "OFF"; color: page.discoverable ? Colors.accent : Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; Layout.preferredWidth: 24 }
    }

    Text {
        visible: page.status.length > 0
        text: page.status
        color: page.status.indexOf("FAILED") >= 0 ? Colors.alert : Colors.accent
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    Text {
        visible: !page.powered
        text: "BLUETOOTH RADIO IS OFF"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
    }

    Text {
        visible: page.powered && page.devices.length === 0
        text: "NO DEVICES - PUT YOUR DEVICE IN PAIRING MODE AND PRESS SCAN"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    ListView {
        id: deviceList
        Layout.fillWidth: true
        Layout.fillHeight: true
        focus: page.visible && page.keyboardActive && page.powered
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Up) {
                if (count > 0) currentIndex = Math.max(0, currentIndex - 1)
                event.accepted = true
            } else if (event.key === Qt.Key_Down) {
                if (count > 0) currentIndex = Math.min(count - 1, currentIndex + 1)
                event.accepted = true
            } else if (event.key === Qt.Key_Return ||
                       event.key === Qt.Key_Enter ||
                       event.key === Qt.Key_Space) {
                if (currentIndex >= 0 && currentIndex < page.devices.length) {
                    const d = page.devices[currentIndex]
                    page.act(d.mac, d.name, d.paired, d.connected)
                }
                event.accepted = true
            }
        }
        Component.onCompleted: if (count > 0) currentIndex = 0
        onCountChanged: {
            if (count === 0) currentIndex = -1
            else if (currentIndex < 0) currentIndex = 0
            else if (currentIndex >= count) currentIndex = count - 1
        }
        visible: page.powered
        clip: true
        spacing: 4
        model: page.devices

        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 32
            color: ListView.isCurrentItem ? Qt.alpha(Colors.accent, 0.10) : (rowArea.containsMouse ? Qt.alpha(Colors.accent, rowArea.pressed ? 0.14 : 0.06) : "transparent")
            Behavior on color { ColorAnimation { duration: 100 } }
            border.width: 1
            border.color: (modelData.connected || ListView.isCurrentItem) ? Colors.accent : (rowArea.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.3))

            Rectangle {
                x: 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: (rowArea.containsMouse && !row.modelData.connected) ? parent.height - 10 : 0
                color: Colors.accent
                Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }

            Text {
                x: 10 + ((rowArea.containsMouse && !row.modelData.connected) ? 3 : 0)
                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 120
                elide: Text.ElideRight
                text: row.modelData.name
                color: (row.modelData.connected || rowArea.containsMouse) ? Colors.accent : Colors.fg
                Behavior on color { ColorAnimation { duration: 100 } }
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.connected ? "[CONNECTED]" : (row.modelData.paired ? "[PAIRED]" : "[NEW]")
                color: row.modelData.connected ? Colors.accent : Colors.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
            }

            MouseArea {
                id: rowArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    deviceList.currentIndex = row.index
                    page.act(row.modelData.mac, row.modelData.name, row.modelData.paired, row.modelData.connected)
                }
            }
        }
    }
}
