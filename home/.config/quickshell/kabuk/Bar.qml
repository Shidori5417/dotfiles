import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Üst bar: [çalışma alanları | pencere başlığı]   [saat]   [tepsi | ağ | ses | pil | güç]
PanelWindow {
    id: bar

    required property ShellScreen modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "kabuk-bar"

    Rectangle {
        anchors.fill: parent
        color: Theme.a(Theme.bg, 0.86)

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.a(Theme.fg, 0.06)
        }
    }

    // Sol
    RowLayout {
        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 14

        Workspaces {
            monitorName: bar.screen?.name ?? ""
        }

        Text {
            Layout.maximumWidth: bar.width * 0.3
            text: Hyprland.activeToplevel?.title ?? ""
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 13
        }
    }

    // Orta
    Clock {
        anchors.centerIn: parent
    }

    // Sağ
    RowLayout {
        anchors {
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 16

        Tray {
            barWindow: bar
        }
        Network {}
        Volume {}
        Battery {}

        BarIcon {
            glyph: State.dnd ? "󰂛" : "󰂚"
            tint: State.dnd ? Theme.yellow : Theme.fg
            onClicked: State.dnd = !State.dnd
        }

        BarIcon {
            glyph: "󰐥"
            onClicked: State.powerOpen = !State.powerOpen
        }
    }
}
