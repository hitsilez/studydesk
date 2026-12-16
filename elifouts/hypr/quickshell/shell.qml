import QtQuick
import Quickshell
import "shared"
import "Space/common"
import "Space/bar"
import "Space/bar/menus"

ShellRoot {
    Component.onCompleted: StoreShared.refresh()

    Variants {
        model: Quickshell.screens
        Scope {
            id: per
            required property var modelData
            Bar { screen: per.modelData }
        }
    }

    Binding { target: MediaShared; property: "side"; value: "left" }
}
