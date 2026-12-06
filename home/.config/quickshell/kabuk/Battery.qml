import QtQuick
import Quickshell.Services.UPower

// Pil: yalnızca dizüstünde görünür. Tıklayınca güç profilini değiştirir.
BarIcon {
    readonly property var dev: UPower.displayDevice
    readonly property real pct: (dev?.percentage ?? 0) * 100
    readonly property bool charging: dev?.state === UPowerDeviceState.Charging
                                  || dev?.state === UPowerDeviceState.FullyCharged

    visible: dev?.isLaptopBattery ?? false

    glyph: charging ? "󰂄"
         : pct > 90 ? "󰁹" : pct > 70 ? "󰂀" : pct > 50 ? "󰁾"
         : pct > 30 ? "󰁼" : pct > 15 ? "󰁺" : "󰂎"
    label: Math.round(pct) + "%"
    tint: !charging && pct <= 15 ? Theme.red : Theme.fg

    onClicked: State.run(["dot-powerprofile", "next"])
}
