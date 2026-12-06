import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland
import Quickshell.Widgets

// Bildirim sunucusu (org.freedesktop.Notifications). mako/dunst/swaync'nin yerini alır.
//  - Sağ üstte açılır kutular, süre dolunca kaybolur (kritikler kalır)
//  - Tıklayınca varsayılan eylem çalışır, sağ tık kapatır
//  - Rahatsız etme modunda yalnızca kritik bildirimler gösterilir
Scope {
    id: root

    property var popups: []

    function remove(n) {
        popups = popups.filter(p => p !== n);
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            if (State.dnd && n.urgency !== NotificationUrgency.Critical)
                return; // izlenmeyen bildirim otomatik atılır
            n.tracked = true;
            n.closed.connect(() => root.remove(n));
            root.popups = [n].concat(root.popups).slice(0, 6);
        }
    }

    IpcHandler {
        target: "notifs"

        function dismissAll(): void {
            for (const n of server.trackedNotifications.values.slice())
                n.dismiss();
            root.popups = [];
        }
        function toggleDnd(): void {
            State.dnd = !State.dnd; // durum bar'daki zil ikonunda görünür
        }
    }

    PanelWindow {
        visible: root.popups.length > 0

        anchors {
            top: true
            right: true
        }
        margins {
            top: 8
            right: 8
        }
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: 0
        implicitWidth: 380
        implicitHeight: column.implicitHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "kabuk-notifications"

        ColumnLayout {
            id: column
            width: parent.width
            spacing: 8

            Repeater {
                model: root.popups

                Rectangle {
                    id: card

                    required property Notification modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical

                    Layout.fillWidth: true
                    implicitHeight: content.implicitHeight + 24
                    radius: Theme.radius
                    color: Theme.a(Theme.bg, 0.92)
                    border.width: 1
                    border.color: critical ? Theme.red : Theme.a(Theme.fg, 0.08)

                    Timer {
                        running: !card.critical && !hover.containsMouse
                        interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout * 1000 : 5000
                        onTriggered: card.modelData.expire()
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            const def = card.modelData.actions.find(a => a.identifier === "default");
                            if (mouse.button === Qt.LeftButton && def)
                                def.invoke();
                            card.modelData.dismiss();
                        }
                    }

                    RowLayout {
                        id: content
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        IconImage {
                            readonly property string src: card.modelData.image !== "" ? card.modelData.image
                                : card.modelData.appIcon !== "" ? Quickshell.iconPath(card.modelData.appIcon, true)
                                : ""
                            visible: src !== ""
                            source: src
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40
                            Layout.alignment: Qt.AlignTop
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.appName
                                visible: text !== ""
                                color: Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 11
                            }
                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.summary
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                color: Theme.fg
                                font.family: Theme.font
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.body
                                visible: text !== ""
                                textFormat: Text.StyledText
                                wrapMode: Text.Wrap
                                maximumLineCount: 5
                                elide: Text.ElideRight
                                color: Theme.a(Theme.fg, 0.85)
                                font.family: Theme.font
                                font.pixelSize: 13
                            }

                            // Eylem düğmeleri ("default" hariç)
                            RowLayout {
                                Layout.topMargin: 4
                                spacing: 6
                                visible: card.modelData.actions.some(a => a.identifier !== "default")

                                Repeater {
                                    model: card.modelData.actions.filter(a => a.identifier !== "default")

                                    Rectangle {
                                        required property NotificationAction modelData
                                        implicitWidth: label.implicitWidth + 20
                                        implicitHeight: 26
                                        radius: 8
                                        color: btn.containsMouse ? Theme.overlay : Theme.surface

                                        Text {
                                            id: label
                                            anchors.centerIn: parent
                                            text: parent.modelData.text
                                            color: Theme.fg
                                            font.family: Theme.font
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            id: btn
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                parent.modelData.invoke();
                                                card.modelData.dismiss();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
