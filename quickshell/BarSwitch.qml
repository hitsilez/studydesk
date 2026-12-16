import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: sw
    property string which: "blueprint"

    FileView {
        path: Quickshell.env("HOME") + "/studydesk/state/bar"
        watchChanges: true
        onLoaded: sw.which = text().trim()
        onFileChanged: reload()
        onLoadFailed: sw.which = "blueprint"
    }

    LazyLoader {
        active: sw.which !== "space" && sw.which !== "elifouts"
        component: Bar {}
    }

    LazyLoader {
        active: sw.which === "space"
        component: SpaceBar {}
    }

    Process {
        command: ["qs", "-p", Quickshell.env("HOME") + "/studydesk/elifouts/hypr/quickshell"]
        running: sw.which === "elifouts"
    }
}
