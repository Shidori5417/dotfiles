import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// Sistem tepsisi: sol tık uygulamayı açar, sağ tık menüyü gösterir
Row {
    id: root

    required property var barWindow

    spacing: 10

    Repeater {
        model: SystemTray.items.values

        MouseArea {
            id: item

            required property SystemTrayItem modelData

            width: 18
            height: 18
            anchors.verticalCenter: parent.verticalCenter
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor

            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                    modelData.activate();
                } else if (modelData.hasMenu) {
                    const p = item.mapToItem(null, 0, item.height + 6);
                    modelData.display(root.barWindow, p.x, p.y);
                }
            }

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
            }
        }
    }
}
