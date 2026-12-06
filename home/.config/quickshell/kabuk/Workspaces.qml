import QtQuick
import Quickshell.Hyprland

// Bu monitördeki çalışma alanları. Aktif olan uzun hap şeklinde gösterilir.
Row {
    id: root

    property string monitorName: ""

    spacing: 6

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0 && w.monitor?.name === root.monitorName)
        .sort((x, y) => x.id - y.id)

    Repeater {
        model: root.workspaces

        Rectangle {
            id: pill

            required property HyprlandWorkspace modelData
            readonly property bool isActive: modelData.active

            anchors.verticalCenter: parent.verticalCenter
            width: isActive ? 30 : 18
            height: 18
            radius: 9
            color: isActive ? Theme.accent
                 : modelData.urgent ? Theme.red
                 : area.containsMouse ? Theme.overlay
                 : Theme.surface

            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 160 } }

            Text {
                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.isActive ? Theme.bg : Theme.muted
                font.family: Theme.font
                font.pixelSize: 10
                font.bold: true
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: pill.modelData.activate()
            }
        }
    }
}
