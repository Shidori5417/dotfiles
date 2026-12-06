import QtQuick
import Quickshell.Services.Pipewire

// Ses: tekerlekle ayarla, sol tık wiremix, orta tık sessiz
BarIcon {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true

    PwObjectTracker {
        objects: [root.sink]
    }

    glyph: muted ? "󰝟" : volume > 0.6 ? "󰕾" : volume > 0.25 ? "󰖀" : "󰕿"
    label: Math.round(volume * 100) + "%"
    tint: muted ? Theme.muted : Theme.fg

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton && sink?.audio)
            sink.audio.muted = !sink.audio.muted;
        else
            State.tui("Ses", ["wiremix"]);
    }

    onScrolled: delta => {
        if (!sink?.audio) return;
        const step = delta > 0 ? 0.05 : -0.05;
        sink.audio.volume = Math.max(0, Math.min(1.5, sink.audio.volume + step));
    }
}
