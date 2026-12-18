import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: win
    property bool open: false
    property var goals: []
    property real slide: open ? 1 : 0
    property int focusSub: -1
    signal closeRequested()
    Behavior on slide { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    onOpenChanged: { if (open) Qt.callLater(() => input.forceActiveFocus()) }

    visible: slide > 0.001
    color: "transparent"
    exclusiveZone: 0
    implicitWidth: 372
    implicitHeight: 560
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "studydesk-goals"
    anchors { top: true; left: true }
    margins { top: 34; left: 8 }

    function two(n) { return (n < 10 ? "0" : "") + n }
    function swText(ms) { const s = Math.floor(ms / 1000); return two(Math.floor(s / 3600)) + ":" + two(Math.floor(s / 60) % 60) + ":" + two(s % 60) }
    function mmss(ms) { const s = Math.max(0, Math.ceil(ms / 1000)); return two(Math.floor(s / 60)) + ":" + two(s % 60) }
    function save() { store.setText(JSON.stringify(win.goals)) }
    function notify(msg) { Quickshell.execDetached(["notify-send", "-u", "critical", "Goals", msg]) }

    function patch(i, p) {
        win.focusSub = -1
        const g = win.goals.slice()
        g[i] = Object.assign({}, g[i], p)
        win.goals = g
        save()
    }
    function patchSub(i, j, p) {
        win.focusSub = -1
        const g = win.goals.slice()
        const s = (g[i].s || []).slice()
        s[j] = Object.assign({}, s[j], p)
        g[i] = Object.assign({}, g[i], { s: s })
        win.goals = g
        save()
    }

    property bool swRunning: false
    property real swBase: 0
    property real swStart: 0
    property real swMs: 0
    function swToggle() { if (swRunning) { swBase = swBase + (Date.now() - swStart); swRunning = false } else { swStart = Date.now(); swRunning = true } swMs = swRunning ? swBase + (Date.now() - swStart) : swBase }
    function swReset() { swRunning = false; swBase = 0; swMs = 0 }
    Timer { interval: 250; running: win.swRunning; repeat: true; onTriggered: win.swMs = win.swBase + (Date.now() - win.swStart) }

    property int runIdx: -1
    property real runStart: 0
    property real nowMs: 0
    property bool warned: false
    function left(i) {
        const g = win.goals[i]
        if (!g || !g.m) return 0
        return g.m * 60000 - (g.u || 0) - (win.runIdx === i ? win.nowMs - win.runStart : 0)
    }
    function stopRun() {
        if (win.runIdx < 0) return
        const k = win.runIdx
        const g = win.goals[k]
        patch(k, { u: Math.min((g.m || 0) * 60000, (g.u || 0) + (Date.now() - win.runStart)) })
        win.runIdx = -1
    }
    function play(i) {
        if (win.runIdx === i) { stopRun(); return }
        stopRun()
        if (left(i) <= 0) return
        win.warned = false
        win.runStart = Date.now()
        win.nowMs = win.runStart
        win.runIdx = i
    }
    function resetTask(i) {
        if (win.runIdx === i) win.runIdx = -1
        patch(i, { u: 0 })
    }
    Timer {
        interval: 250
        running: win.runIdx >= 0
        repeat: true
        onTriggered: {
            win.nowMs = Date.now()
            const r = win.left(win.runIdx)
            if (r <= 0) {
                const t = win.goals[win.runIdx].t
                win.stopRun()
                win.notify("Time is up: " + t)
            } else if (r <= 20000 && !win.warned) {
                win.warned = true
                win.notify("20 seconds left: " + win.goals[win.runIdx].t)
            }
        }
    }

    property int subG: -1
    property int subS: -1
    property real subStart: 0
    property real subNow: 0
    function subUsed(i, j) {
        const g = win.goals[i]
        const s = g && g.s ? g.s[j] : null
        if (!s) return 0
        return (s.u || 0) + (win.subG === i && win.subS === j ? win.subNow - win.subStart : 0)
    }
    function stopSub() {
        if (win.subG < 0) return
        const i = win.subG
        const j = win.subS
        patchSub(i, j, { u: (win.goals[i].s[j].u || 0) + (Date.now() - win.subStart) })
        win.subG = -1
        win.subS = -1
    }
    function playSub(i, j) {
        if (win.subG === i && win.subS === j) { stopSub(); return }
        stopSub()
        win.subG = i
        win.subS = j
        win.subStart = Date.now()
        win.subNow = win.subStart
    }
    function resetSub(i, j) {
        if (win.subG === i && win.subS === j) { win.subG = -1; win.subS = -1 }
        patchSub(i, j, { u: 0 })
    }
    function toggleSub(i, j) {
        if (win.subG === i && win.subS === j) stopSub()
        patchSub(i, j, { d: !win.goals[i].s[j].d })
    }
    function removeSub(i, j) {
        win.focusSub = -1
        if (win.subG === i) {
            if (win.subS === j) { win.subG = -1; win.subS = -1 }
            else if (win.subS > j) win.subS = win.subS - 1
        }
        const g = win.goals.slice()
        const s = (g[i].s || []).slice()
        s.splice(j, 1)
        g[i] = Object.assign({}, g[i], { s: s })
        win.goals = g
        save()
    }
    function addSub(i, t) {
        t = t.trim()
        if (t.length === 0) return
        patch(i, { s: (win.goals[i].s || []).concat([{ t: t, d: false, u: 0 }]), o: true })
        win.focusSub = i
    }
    Timer { interval: 1000; running: win.subG >= 0; repeat: true; onTriggered: win.subNow = Date.now() }

    function add(t, m) {
        t = t.trim()
        if (t.length === 0) return
        win.focusSub = -1
        win.goals = win.goals.concat([{ t: t, d: false, m: m || 0, u: 0, o: false, s: [] }])
        save()
    }
    function toggle(i) {
        if (win.runIdx === i) stopRun()
        patch(i, { d: !win.goals[i].d })
    }
    function toggleOpen(i) { patch(i, { o: !win.goals[i].o }) }
    function remove(i) {
        win.focusSub = -1
        if (win.runIdx === i) win.runIdx = -1
        else if (win.runIdx > i) win.runIdx = win.runIdx - 1
        if (win.subG === i) { win.subG = -1; win.subS = -1 }
        else if (win.subG > i) win.subG = win.subG - 1
        const g = win.goals.slice()
        g.splice(i, 1)
        win.goals = g
        save()
    }
    function submit() {
        win.add(input.text, parseInt(mins.text) || 0)
        input.text = ""
        mins.text = ""
        input.forceActiveFocus()
    }

    FileView {
        id: store
        path: Quickshell.env("HOME") + "/studydesk/state/goals.json"
        onLoaded: { try { win.goals = JSON.parse(text()) } catch (e) { win.goals = [] } }
        onLoadFailed: win.goals = []
    }

    Rectangle {
        id: card
        width: parent.width
        height: parent.height
        y: -(1 - win.slide) * (height + 40)
        color: Qt.alpha(Colors.bg, 0.94)
        border.width: 1
        border.color: Qt.alpha(Colors.accent, 0.5)

        Text { x: 16; y: 14; text: "GOALS"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
        Text { anchors.right: parent.right; anchors.rightMargin: 16; y: 14; text: win.goals.filter(g => g.d).length + " / " + win.goals.length; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Rectangle { x: 16; y: 38; width: parent.width - 32; height: 1; color: Qt.alpha(Colors.accent, 0.3) }

        Text { x: 16; y: 50; text: win.swText(win.swMs); color: win.swRunning ? Colors.accent : Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 24; font.bold: true }
        Rectangle {
            x: parent.width - 16 - 64 - 8 - 84
            y: 54
            width: 84
            height: 28
            color: "transparent"
            border.width: 1
            border.color: Colors.accent
            Text { anchors.centerIn: parent; text: win.swRunning ? "PAUSE" : "START"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { anchors.fill: parent; onClicked: win.swToggle() }
        }
        Rectangle {
            x: parent.width - 16 - 64
            y: 54
            width: 64
            height: 28
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(Colors.fg, 0.5)
            Text { anchors.centerIn: parent; text: "RESET"; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
            MouseArea { anchors.fill: parent; onClicked: win.swReset() }
        }
        Rectangle { x: 16; y: 90; width: parent.width - 32; height: 1; color: Qt.alpha(Colors.accent, 0.3) }

        ListView {
            x: 16
            y: 102
            width: parent.width - 32
            height: parent.height - 172
            clip: true
            spacing: 6
            model: win.goals
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property var subs: modelData.s || []
                readonly property int subDone: subs.filter(s => s.d).length
                readonly property bool timed: (modelData.m || 0) > 0
                readonly property real rem: timed ? win.left(index) : 0
                readonly property bool running: win.runIdx === index
                readonly property bool warn: timed && !modelData.d && rem > 0 && rem <= 20000
                readonly property bool over: timed && rem <= 0
                width: ListView.view.width
                height: 30 + (modelData.o ? subCol.height + 6 : 0)
                Component.onCompleted: Qt.callLater(() => { if (win.focusSub === row.index) subInput.forceActiveFocus() })

                Rectangle {
                    y: 5
                    width: 20
                    height: 20
                    color: "transparent"
                    border.width: 1
                    border.color: row.modelData.d ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
                    Rectangle { visible: row.modelData.d; anchors.centerIn: parent; width: 10; height: 10; color: Colors.accent }
                }
                Text {
                    x: 32
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    width: parent.width - 32 - (row.timed ? 158 : 54)
                    text: row.modelData.t + (row.subs.length > 0 ? "  " + row.subDone + "/" + row.subs.length : "")
                    elide: Text.ElideRight
                    color: row.modelData.d ? Colors.muted : Colors.fg
                    font.strikeout: row.modelData.d
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }
                MouseArea { x: 0; y: 0; width: parent.width - (row.timed ? 158 : 54); height: 30; onClicked: win.toggle(row.index) }

                Text {
                    id: timeText
                    visible: row.timed
                    anchors.right: parent.right
                    anchors.rightMargin: 96
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    width: 54
                    horizontalAlignment: Text.AlignRight
                    text: win.mmss(row.rem)
                    color: row.over ? Colors.alert : row.warn ? Colors.warn : row.running ? Colors.accent : row.modelData.d ? Colors.muted : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    SequentialAnimation on opacity {
                        running: row.warn && row.running
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.3; duration: 400 }
                        NumberAnimation { to: 1; duration: 400 }
                        onRunningChanged: if (!running) timeText.opacity = 1
                    }
                }
                Text {
                    visible: row.timed
                    anchors.right: parent.right
                    anchors.rightMargin: 72
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    text: row.running ? "\uf04c" : "\uf04b"
                    color: row.over ? Colors.muted : Colors.accent
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: win.play(row.index) }
                }
                Text {
                    visible: row.timed
                    anchors.right: parent.right
                    anchors.rightMargin: 48
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    text: "\uf0e2"
                    color: resetArea.containsMouse ? Colors.fg : Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    MouseArea { id: resetArea; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; onClicked: win.resetTask(row.index) }
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 24
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    text: row.modelData.o ? "\uf078" : "\uf054"
                    color: row.subs.length > 0 ? Colors.accent : Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: win.toggleOpen(row.index) }
                }
                Text {
                    anchors.right: parent.right
                    y: 0
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    text: "x"
                    color: delArea.containsMouse ? Colors.alert : Colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    MouseArea { id: delArea; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; onClicked: win.remove(row.index) }
                }

                Column {
                    id: subCol
                    visible: row.modelData.o === true
                    x: 24
                    y: 34
                    width: parent.width - 24
                    spacing: 2
                    Repeater {
                        model: row.subs
                        delegate: Item {
                            id: sub
                            required property var modelData
                            required property int index
                            readonly property bool going: win.subG === row.index && win.subS === index
                            width: subCol.width
                            height: 26
                            Rectangle {
                                y: 5
                                width: 16
                                height: 16
                                color: "transparent"
                                border.width: 1
                                border.color: sub.modelData.d ? Colors.accent : Qt.alpha(Colors.fg, 0.5)
                                Rectangle { visible: sub.modelData.d; anchors.centerIn: parent; width: 8; height: 8; color: Colors.accent }
                            }
                            Text {
                                x: 26
                                height: 26
                                verticalAlignment: Text.AlignVCenter
                                width: parent.width - 26 - 124
                                text: sub.modelData.t
                                elide: Text.ElideRight
                                color: sub.modelData.d ? Colors.muted : Colors.fg
                                font.strikeout: sub.modelData.d
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }
                            MouseArea { x: 0; y: 0; width: parent.width - 124; height: 26; onClicked: win.toggleSub(row.index, sub.index) }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 58
                                height: 26
                                verticalAlignment: Text.AlignVCenter
                                width: 62
                                horizontalAlignment: Text.AlignRight
                                text: win.swText(win.subUsed(row.index, sub.index))
                                color: sub.going ? Colors.accent : sub.modelData.d ? Colors.muted : Colors.fg
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 38
                                height: 26
                                verticalAlignment: Text.AlignVCenter
                                text: sub.going ? "\uf04c" : "\uf04b"
                                color: Colors.accent
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: win.playSub(row.index, sub.index) }
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 18
                                height: 26
                                verticalAlignment: Text.AlignVCenter
                                text: "\uf0e2"
                                color: subReset.containsMouse ? Colors.fg : Colors.muted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                MouseArea { id: subReset; anchors.fill: parent; anchors.margins: -5; hoverEnabled: true; onClicked: win.resetSub(row.index, sub.index) }
                            }
                            Text {
                                anchors.right: parent.right
                                height: 26
                                verticalAlignment: Text.AlignVCenter
                                text: "x"
                                color: subDel.containsMouse ? Colors.alert : Colors.muted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                MouseArea { id: subDel; anchors.fill: parent; anchors.margins: -5; hoverEnabled: true; onClicked: win.removeSub(row.index, sub.index) }
                            }
                        }
                    }
                    Rectangle {
                        width: subCol.width
                        height: 26
                        color: "transparent"
                        border.width: 1
                        border.color: subInput.activeFocus ? Colors.accent : Qt.alpha(Colors.fg, 0.3)
                        TextInput {
                            id: subInput
                            x: 8
                            width: parent.width - 16
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            color: Colors.fg
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            onAccepted: { win.addSub(row.index, text); text = "" }
                            Keys.onEscapePressed: win.closeRequested()
                            Text { visible: subInput.text.length === 0; text: "Add a step..."; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
                        }
                    }
                }
            }
        }

        Rectangle {
            x: 16
            y: parent.height - 52
            width: parent.width - 32
            height: 36
            color: "transparent"
            border.width: 1
            border.color: (input.activeFocus || mins.activeFocus) ? Colors.accent : Qt.alpha(Colors.fg, 0.4)
            Rectangle { x: 8; y: 8; width: 20; height: 20; color: "transparent"; border.width: 1; border.color: Qt.alpha(Colors.fg, 0.5) }
            TextInput {
                id: input
                x: 40
                width: parent.width - 146
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: Colors.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                KeyNavigation.tab: mins
                onAccepted: win.submit()
                Keys.onEscapePressed: win.closeRequested()
                Text { visible: input.text.length === 0; text: win.goals.length === 0 ? "Write your first goal..." : "Add a goal..."; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12 }
            }
            Rectangle { x: parent.width - 100; y: 8; width: 1; height: 20; color: Qt.alpha(Colors.fg, 0.3) }
            TextInput {
                id: mins
                x: parent.width - 92
                width: 50
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: Colors.fg
                validator: IntValidator { bottom: 0; top: 999 }
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 12
                KeyNavigation.backtab: input
                onAccepted: win.submit()
                Keys.onEscapePressed: win.closeRequested()
                Text { visible: mins.text.length === 0; text: "min"; color: Colors.muted; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12 }
            }
            Rectangle {
                x: parent.width - 34
                y: 6
                width: 24
                height: 24
                color: "transparent"
                border.width: 1
                border.color: Colors.accent
                Text { anchors.centerIn: parent; text: "+"; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 14 }
                MouseArea { anchors.fill: parent; onClicked: win.submit() }
            }
        }
    }
}
