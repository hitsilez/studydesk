import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 16

    PageTitle { title: "Default apps"; note: "System - choose what opens your files" }
    AppChooser { category: "browser"; label: "WEB BROWSER" }
    AppChooser { category: "video"; label: "VIDEO PLAYER" }
    AppChooser { category: "music"; label: "MUSIC PLAYER" }
    Item { Layout.fillHeight: true }

    Text {
        text: "INSTALL MORE APPS AND THEY APPEAR HERE"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
    }
}
