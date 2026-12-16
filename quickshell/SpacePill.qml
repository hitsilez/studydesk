import QtQuick

Item {
    id: pill
    property real padL: 14
    property real padR: 14
    default property alias content: inner.data

    width: inner.implicitWidth + padL + padR
    height: 28

    component Bracket: Item {
        property bool atRight: false
        property bool atBottom: false
        width: 7
        height: 7
        Rectangle { width: 7; height: 1; y: parent.atBottom ? 6 : 0; color: Colors.accent; opacity: 0.9 }
        Rectangle { width: 1; height: 7; x: parent.atRight ? 6 : 0; color: Colors.accent; opacity: 0.9 }
    }

    Rectangle {
        anchors.fill: parent
        border.width: 1
        border.color: Qt.alpha(Colors.accent, 0.4)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Colors.bg, 0.72) }
            GradientStop { position: 1; color: Qt.alpha(Colors.bg, 0.42) }
        }
    }

    Repeater {
        model: 4
        Bracket {
            required property int index
            atRight: index % 2 === 1
            atBottom: index > 1
            x: atRight ? pill.width - 7 : 0
            y: atBottom ? pill.height - 7 : 0
        }
    }

    Row {
        id: inner
        x: pill.padL
        height: 28
        spacing: 14
    }
}
