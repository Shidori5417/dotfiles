import QtQuick
import Quickshell.Networking

// Ağ durumu (NetworkManager). Tıklayınca nmtui açılır.
BarIcon {
    readonly property var connected: Networking.devices.values.find(d => d.connected) ?? null
    readonly property bool isWifi: connected?.type === DeviceType.Wifi
    readonly property real strength: isWifi
        ? (connected.networks.values.find(n => n.connected)?.signalStrength ?? 0)
        : 1

    glyph: !connected ? "󰤭"
         : !isWifi ? "󰈀"
         : strength > 0.75 ? "󰤨"
         : strength > 0.5 ? "󰤥"
         : strength > 0.25 ? "󰤢"
         : "󰤟"
    tint: connected ? Theme.fg : Theme.muted

    onClicked: State.tui("Ağ", ["nmtui"])
}
