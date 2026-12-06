pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Renkler `dot theme` tarafından ~/.config/dot/current/colors.json dosyasına yazılır.
// Dosya izlenir: tema değişince kabuk yeniden başlatılmadan güncellenir.
Singleton {
    id: root

    property var c: ({})

    readonly property color bg:      c.bg      ?? "#14161c"
    readonly property color surface: c.surface ?? "#1d2029"
    readonly property color overlay: c.overlay ?? "#2a2e3a"
    readonly property color fg:      c.fg      ?? "#e3e5ec"
    readonly property color muted:   c.muted   ?? "#8a8fa3"
    readonly property color accent:  c.accent  ?? "#7aa7ff"
    readonly property color accent2: c.accent2 ?? "#c49bff"
    readonly property color red:     c.red     ?? "#f2777a"
    readonly property color green:   c.green   ?? "#8fd694"
    readonly property color yellow:  c.yellow  ?? "#f0c674"

    readonly property string font: "Inter"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property int radius: 12
    readonly property int barHeight: 34

    // Rengi verilen saydamlıkla döndürür
    function a(col, alpha) {
        return Qt.rgba(col.r, col.g, col.b, alpha);
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/dot/current/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.c = JSON.parse(text());
            } catch (e) {
                console.warn("kabuk: colors.json okunamadı:", e);
            }
        }
    }
}
