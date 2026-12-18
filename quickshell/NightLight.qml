import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: nl

    FileView {
        path: Quickshell.env("HOME") + "/studydesk/state/nightlight"
        watchChanges: true
        onLoaded: nl.apply(text().trim())
        onFileChanged: reload()
        onLoadFailed: nl.apply("off")
    }

    function apply(s) {
        const p = s.split(/\s+/)
        const t = Math.max(2500, Math.min(6500, parseInt(p[1]) || 4200))
        if (p[0] === "on")
            Quickshell.execDetached(["sh", "-c", "pkill -x hyprsunset; sleep 0.3; exec setsid hyprsunset -t " + t + " >/dev/null 2>&1"])
        else
            Quickshell.execDetached(["pkill", "-x", "hyprsunset"])
    }
}
