import QtQuick
import Quickshell

// Saat ve tarih (sistem diline göre). Dakikada bir güncellenir.
Text {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    text: clock.date.toLocaleString(Qt.locale(), "ddd d MMM   HH:mm")
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: 13
    font.weight: Font.DemiBold
    font.features: { "tnum": 1 }
}
