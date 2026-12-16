import QtQuick
import Quickshell.Hyprland

Item {
    id: stars
    property var ids: [1, 2]
    property int focused: 1
    signal pick(int id)
    readonly property int gap: 22

    function count(id) {
        for (const w of Hyprland.workspaces.values)
            if (w.id === id) return w.toplevels.values.length
        return 0
    }

    width: ids.length * gap
    height: 28

    Repeater {
        model: stars.ids
        Item {
            id: star
            required property int modelData
            required property int index
            readonly property bool lit: modelData === stars.focused
            readonly property int windows: stars.count(modelData)
            readonly property int moons: lit ? 0 : Math.min(3, Math.max(0, windows - 1))
            x: index * stars.gap
            width: stars.gap
            height: stars.height

            Rectangle { visible: star.lit; anchors.centerIn: parent; width: 18; height: 18; radius: 9; color: Qt.alpha(Colors.accent, 0.14) }
            Rectangle { visible: star.lit; anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: Qt.alpha(Colors.accent, 0.3) }
            Rectangle { visible: star.lit; anchors.centerIn: parent; width: 7; height: 7; radius: 3.5; color: Colors.accent }

            Rectangle {
                visible: !star.lit
                anchors.centerIn: parent
                width: star.windows > 0 ? 6 : 4
                height: width
                radius: width / 2
                color: Qt.alpha(Colors.fg, (star.windows > 0 ? 0.6 : 0.22) + (area.containsMouse ? 0.3 : 0))
            }

            Repeater {
                model: star.moons
                Rectangle {
                    required property int index
                    readonly property real a: index * 2 * Math.PI / star.moons
                    x: star.width / 2 - 1 + 7 * Math.cos(a)
                    y: star.height / 2 - 1 + 7 * Math.sin(a)
                    width: 2
                    height: 2
                    radius: 1
                    color: Qt.alpha(Colors.fg, 0.55)
                }
            }

            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: stars.pick(star.modelData) }
        }
    }

    WheelHandler {
        onWheel: e => {
            const i = stars.ids.indexOf(stars.focused)
            const n = Math.max(0, Math.min(stars.ids.length - 1, i + (e.angleDelta.y > 0 ? -1 : 1)))
            stars.pick(stars.ids[n])
        }
    }
}
