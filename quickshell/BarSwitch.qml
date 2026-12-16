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
        active: sw.which !== "space"
        component: Bar {}
    }

    LazyLoader {
        active: sw.which === "space"
        component: SpaceBar {}
    }
}
