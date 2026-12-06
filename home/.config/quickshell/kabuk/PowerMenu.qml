import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

// Güç menüsü: ok tuşları / harf kısayolları / fare ile seçilir
Scope {
    id: root

    readonly property var actions: [
        { key: "L", glyph: "󰌾", label: "Kilitle",          cmd: ["loginctl", "lock-session"] },
        { key: "S", glyph: "󰤄", label: "Uyku",             cmd: ["systemctl", "suspend"] },
        { key: "E", glyph: "󰍃", label: "Oturumu kapat",    cmd: ["uwsm", "stop"] },
        { key: "R", glyph: "󰜉", label: "Yeniden başlat",   cmd: ["systemctl", "reboot"] },
        { key: "P", glyph: "󰐥", label: "Kapat",            cmd: ["systemctl", "poweroff"] },
    ]
    property int current: 0

    function run(i) {
        State.powerOpen = false;
        Quickshell.execDetached(actions[i].cmd);
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            State.powerOpen = !State.powerOpen;
        }
    }

    PanelWindow {
        visible: State.powerOpen
        onVisibleChanged: if (visible) { root.current = 0; keys.forceActiveFocus(); }
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.a("#000000", 0.45)
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: State.powerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "kabuk-power"

        MouseArea {
            anchors.fill: parent
            onClicked: State.powerOpen = false
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                const k = event.text.toUpperCase();
                const idx = root.actions.findIndex(a => a.key === k);
                if (event.key === Qt.Key_Escape) State.powerOpen = false;
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                    root.current = (root.current + root.actions.length - 1) % root.actions.length;
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                    root.current = (root.current + 1) % root.actions.length;
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.run(root.current);
                else if (idx >= 0) root.run(idx);
                else return;
                event.accepted = true;
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 18

            Repeater {
                model: root.actions

                Rectangle {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.current === index

                    width: 120
                    height: 132
                    radius: Theme.radius + 6
                    color: selected ? Theme.a(Theme.accent, 0.22) : Theme.a(Theme.bg, 0.9)
                    border.width: selected ? 2 : 1
                    border.color: selected ? Theme.accent : Theme.a(Theme.fg, 0.08)

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.glyph
                            color: tile.selected ? Theme.accent : Theme.fg
                            font.family: Theme.mono
                            font.pixelSize: 36
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.label
                            color: Theme.fg
                            font.family: Theme.font
                            font.pixelSize: 13
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.key
                            color: Theme.muted
                            font.family: Theme.mono
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.current = tile.index
                        onClicked: root.run(tile.index)
                    }
                }
            }
        }
    }
}
