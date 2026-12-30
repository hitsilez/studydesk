import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: page
    spacing: 10

    property bool keyboardActive: false
    property int quality: 720
    property int fps: 30
    property bool touches: true
    property bool audio: true
    property int camw: 288
    property string temp: ""
    property string message: ""
    property bool keepAwake: false
    readonly property string home: Quickshell.env("HOME")
    readonly property string conf: home + "/studydesk/state/recording.conf"
    readonly property real tnum: parseFloat(temp)

    component Choice: Rectangle {
        id: ch
        property string label
        property bool on: false
        signal clicked()
        Layout.preferredWidth: 84
        Layout.preferredHeight: 26
        color: on ? Qt.alpha(Colors.accent, 0.12) : (ma.containsMouse ? Qt.alpha(Colors.accent, ma.pressed ? 0.16 : 0.06) : "transparent")
        Behavior on color { ColorAnimation { duration: 100 } }
        scale: ma.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 80 } }
        border.width: 1
        border.color: on ? Colors.accent : (ma.containsMouse ? Qt.alpha(Colors.accent, 0.7) : Qt.alpha(Colors.fg, 0.4))
        Rectangle {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: (ma.containsMouse && !ch.on) ? parent.height - 8 : 0
            color: Colors.accent
            Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round((parent.width - width) / 2) + ((ma.containsMouse && !ch.on) ? 3 : 0)
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            text: ch.label
            color: (ch.on || ma.containsMouse) ? Colors.accent : Colors.fg
            Behavior on color { ColorAnimation { duration: 100 } }
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ch.clicked() }
    }

    FileView {
        path: page.conf
        watchChanges: true
        onLoaded: {
            const t = text()
            const g = (k, d) => { const m = t.match(new RegExp("^" + k + "=(\\d+)", "m")); return m ? parseInt(m[1]) : d }
            page.quality = g("quality", 720) === 480 ? 480 : 720
            page.fps = g("fps", 30) === 60 ? 60 : 30
            page.touches = g("touches", 1) === 1
            page.audio = g("audio", 1) === 1
        }
        onFileChanged: reload()
    }

    FileView {
        path: page.home + "/studydesk/state/overlay.conf"
        watchChanges: true
        onLoaded: { const m = text().match(/^camw=(\d+)/m); page.camw = m ? parseInt(m[1]) : 288 }
        onFileChanged: reload()
    }
    Process { id: camProc }
    function setCam(w) {
        page.camw = w
        camProc.command = ["sh", "-c", "f=$HOME/studydesk/state/overlay.conf; touch $f; sed -i /^camw=/d $f; echo camw=" + w + " >> $f"]
        camProc.running = true
    }

    Process { id: writer }
    function save() {
        writer.command = ["sh", "-c", "printf 'quality=%s\\nfps=%s\\ntouches=%s\\naudio=%s\\n' " + page.quality + " " + page.fps + " " + (page.touches ? 1 : 0) + " " + (page.audio ? 1 : 0) + " > '" + page.conf + "'"]
        writer.running = true
    }

    Process {
        id: pack
        command: ["sh", "-c", page.home + "/studydesk/bin/streampack >/dev/null; " + page.home + "/studydesk/bin/streamoverlay >/dev/null"]
        onExited: page.message = "OVERLAY PICTURES READY IN VIDEOS/STREAM-ASSETS"
    }

    Process {
        id: idleCheck
        command: ["sh", "-c", "pgrep -x hypridle >/dev/null && echo 0 || echo 1"]
        stdout: SplitParser { onRead: data => page.keepAwake = data.trim() === "1" }
    }
    Process {
        id: idleSet
        onExited: { if (!idleCheck.running) idleCheck.running = true }
    }
    function setAwake(on) {
        page.keepAwake = on
        idleSet.command = ["sh", "-c", on ? "pkill -x hypridle >/dev/null 2>&1 || true" : "pgrep -x hypridle >/dev/null || setsid -f hypridle >/dev/null 2>&1"]
        idleSet.running = true
    }

    Process {
        id: tp
        command: ["sh", "-c", "sensors 2>/dev/null | grep -m1 'Package id 0' | grep -o '+[0-9.]*' | head -1 | tr -d +"]
        stdout: SplitParser { onRead: data => page.temp = data.trim() }
    }
    Timer { interval: 3000; running: page.visible; repeat: true; triggeredOnStart: true; onTriggered: { if (!tp.running) tp.running = true; if (!idleCheck.running) idleCheck.running = true } }

    PageTitle { title: "Recording"; note: "Gameplay - phone view for your videos" }

    RowLayout {
        spacing: 8
        Text { text: "QUALITY"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "480p"; on: page.quality === 480; onClicked: { page.quality = 480; page.save() } }
        Choice { label: "720p"; on: page.quality === 720; onClicked: { page.quality = 720; page.save() } }
    }
    RowLayout {
        spacing: 8
        Text { text: "FRAME RATE"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "30 FPS"; on: page.fps === 30; onClicked: { page.fps = 30; page.save() } }
        Choice { label: "60 FPS"; on: page.fps === 60; onClicked: { page.fps = 60; page.save() } }
    }
    RowLayout {
        spacing: 8
        Text { text: "FINGER TAPS"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "ON"; on: page.touches; onClicked: { page.touches = true; page.save() } }
        Choice { label: "OFF"; on: !page.touches; onClicked: { page.touches = false; page.save() } }
    }
    RowLayout {
        spacing: 8
        Text { text: "PHONE SOUND"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "ON"; on: page.audio; onClicked: { page.audio = true; page.save() } }
        Choice { label: "OFF"; on: !page.audio; onClicked: { page.audio = false; page.save() } }
    }

    RowLayout {
        spacing: 8
        Text { text: "CAMERA SIZE"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "SMALL"; on: page.camw === 208; onClicked: page.setCam(208) }
        Choice { label: "MEDIUM"; on: page.camw === 288; onClicked: page.setCam(288) }
        Choice { label: "LARGE"; on: page.camw === 352; onClicked: page.setCam(352) }
    }
    RowLayout {
        spacing: 8
        Text { text: "KEEP SCREEN ON"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Choice { label: "ON"; on: page.keepAwake; onClicked: { page.setAwake(true); page.message = "SCREEN WILL STAY ON (AUTO-LOCK PAUSED)" } }
        Choice { label: "OFF"; on: !page.keepAwake; onClicked: { page.setAwake(false); page.message = "AUTO-LOCK RESTORED" } }
    }

    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Qt.alpha(Colors.accent, 0.3) }

    RowLayout {
        spacing: 8
        Choice { Layout.preferredWidth: 170; label: "START PHONE VIEW"; onClicked: { Quickshell.execDetached([page.home + "/studydesk/bin/gamecast"]); page.message = "STARTING PHONE VIEW..." } }
        Choice { Layout.preferredWidth: 120; label: "OPEN OBS"; onClicked: { Quickshell.execDetached(["obs"]); page.message = "OPENING OBS..." } }
    }
    RowLayout {
        spacing: 8
        Choice { Layout.preferredWidth: 170; label: "MAKE OVERLAYS"; onClicked: { page.message = "MAKING OVERLAY PICTURES..."; pack.running = true } }
        Choice { Layout.preferredWidth: 120; label: "OPEN FOLDER"; onClicked: Quickshell.execDetached(["dolphin", page.home + "/Videos/stream-assets"]) }
    }
    Text { text: page.message; color: Colors.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }

    RowLayout {
        spacing: 8
        Text { text: "CPU TEMPERATURE"; Layout.preferredWidth: 130; color: Colors.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
        Text { text: page.temp !== "" ? page.temp + "°C" : "--"; color: page.tnum >= 85 ? Colors.alert : (page.tnum >= 75 ? Colors.warn : Colors.accent); font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "ROTATE THE PHONE SIDEWAYS FIRST, THEN PRESS START PHONE VIEW. IN OBS, ADD A SCREEN CAPTURE (PIPEWIRE) AND PICK THE WINDOW CALLED PHONE."
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 8
    }

    Item { Layout.fillHeight: true }
}
