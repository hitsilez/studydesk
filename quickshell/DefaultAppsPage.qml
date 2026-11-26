import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 10

    PageTitle { title: "Default apps"; note: "System - choose what opens your files" }
    AppChooser { category: "browser"; label: "WEB BROWSER" }
    AppChooser { category: "video"; label: "VIDEO PLAYER" }
    AppChooser { category: "music"; label: "MUSIC PLAYER" }
    AppChooser { category: "files"; label: "FILE MANAGER" }
    AppChooser { category: "pdf"; label: "PDF READER" }
    Item { Layout.fillHeight: true }

    Text {
        text: "INSTALL MORE APPS AND THEY APPEAR HERE"
        color: Colors.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 9
    }
}
