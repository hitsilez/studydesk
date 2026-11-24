import QtQuick

Rectangle {
    id: root
    width: 1366
    height: 768
    color: config.bg

    readonly property string mono: "JetBrainsMono Nerd Font"
    property color fgc: config.fg
    property bool failed: false
    property date now: new Date()

    Component.onCompleted: pw.forceActiveFocus()

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Connections {
        target: sddm
        function onLoginFailed() { root.failed = true; pw.text = ""; pw.forceActiveFocus() }
    }

    Canvas {
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.lineWidth = 1
            for (let pass = 0; pass < 2; pass++) {
                ctx.strokeStyle = Qt.rgba(root.fgc.r, root.fgc.g, root.fgc.b, pass === 0 ? 0.05 : 0.11)
                ctx.beginPath()
                for (let x = 0.5, i = 0; x < width; x += 24, i++) {
                    if ((i % 5 === 0) !== (pass === 1)) continue
                    ctx.moveTo(x, 0); ctx.lineTo(x, height)
                }
                for (let y = 0.5, j = 0; y < height; y += 24, j++) {
                    if ((j % 5 === 0) !== (pass === 1)) continue
                    ctx.moveTo(0, y); ctx.lineTo(width, y)
                }
                ctx.stroke()
            }
        }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        spacing: 12

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: config.accent
            font.family: root.mono
            font.pixelSize: 84
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd, d MMMM yyyy").toUpperCase()
            color: config.muted
            font.family: root.mono
            font.pixelSize: 14
        }

        Item { width: 1; height: 16 }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "USER  " + userModel.lastUser
            color: config.fg
            font.family: root.mono
            font.pixelSize: 12
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340
            height: 44
            color: "transparent"
            border.width: 1
            border.color: root.failed ? config.alert : config.accent

            TextInput {
                id: pw
                anchors.fill: parent
                anchors.margins: 12
                clip: true
                echoMode: TextInput.Password
                passwordCharacter: "*"
                color: config.fg
                font.family: root.mono
                font.pixelSize: 16
                cursorDelegate: Rectangle { width: 2; color: config.accent }
                onTextChanged: root.failed = false
                onAccepted: sddm.login(userModel.lastUser, pw.text, sessionModel.lastIndex)
            }

            Text {
                visible: pw.text.length === 0
                anchors.verticalCenter: parent.verticalCenter
                x: 12
                text: "PASSWORD"
                color: config.muted
                font.family: root.mono
                font.pixelSize: 14
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.failed ? "ACCESS DENIED" : "ENTER TO LOG IN"
            color: root.failed ? config.alert : config.muted
            font.family: root.mono
            font.pixelSize: 11
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        Repeater {
            model: [{ t: "RESTART", a: 0 }, { t: "SHUT DOWN", a: 1 }]

            delegate: Rectangle {
                required property var modelData
                width: 110
                height: 28
                color: "transparent"
                border.width: 1
                border.color: area.containsMouse ? config.accent : config.muted

                Text {
                    anchors.centerIn: parent
                    text: modelData.t
                    color: config.fg
                    font.family: root.mono
                    font.pixelSize: 10
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: { if (modelData.a === 0) sddm.reboot(); else sddm.powerOff() }
                }
            }
        }
    }
}
