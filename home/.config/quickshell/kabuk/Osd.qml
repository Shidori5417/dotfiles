import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Ekran üstü gösterge: ses değişince kendiliğinden, parlaklık için
// `qs -c kabuk ipc call osd brightness <0-100>` (dot-brightness bunu çağırır).
Scope {
    id: root

    property string kind: "volume"
    property real value: 0
    property bool muted: false
    property bool shown: false
    property bool ready: false

    readonly property PwNode sink: Pipewire.defaultAudioSink

    function show(k, v, m) {
        kind = k;
        value = v;
        muted = m;
        shown = true;
        hideTimer.restart();
    }

    PwObjectTracker {
        objects: [root.sink]
    }

    // Açılıştaki ilk değer okunurken OSD gösterilmesin
    Timer {
        running: true
        interval: 1500
        onTriggered: root.ready = true
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumesChanged() {
            if (root.ready) root.show("volume", root.sink.audio.volume, root.sink.audio.muted);
        }
        function onMutedChanged() {
            if (root.ready) root.show("volume", root.sink.audio.volume, root.sink.audio.muted);
        }
    }

    IpcHandler {
        target: "osd"

        function brightness(percent: int): void {
            root.show("brightness", percent / 100, false);
        }
    }

    Timer {
        id: hideTimer
        interval: 1400
        onTriggered: root.shown = false
    }

    PanelWindow {
        visible: root.shown
        anchors.bottom: true
        margins.bottom: 80
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 300
        implicitHeight: 52
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "kabuk-osd"
        mask: Region {} // fare tıklamaları altından geçsin

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.a(Theme.bg, 0.92)
            border.width: 1
            border.color: Theme.a(Theme.fg, 0.08)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 14

                Text {
                    text: root.kind === "brightness" ? "󰃠"
                        : root.muted ? "󰝟" : root.value > 0.6 ? "󰕾" : root.value > 0.25 ? "󰖀" : "󰕿"
                    color: Theme.fg
                    font.family: Theme.mono
                    font.pixelSize: 20
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 6
                    radius: 3
                    color: Theme.overlay

                    Rectangle {
                        width: parent.width * Math.min(1, root.value)
                        height: parent.height
                        radius: 3
                        color: root.muted ? Theme.muted : root.value > 1 ? Theme.yellow : Theme.accent
                        Behavior on width { NumberAnimation { duration: 90 } }
                    }
                }

                Text {
                    Layout.preferredWidth: 36
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.value * 100)
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
