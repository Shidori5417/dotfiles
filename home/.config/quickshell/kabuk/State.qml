pragma Singleton
import QtQuick
import Quickshell

// Bileşenler arasında paylaşılan durum
Singleton {
    property bool powerOpen: false
    property string launcherMode: ""   // "", "apps", "clip"
    property bool dnd: false           // rahatsız etme modu

    // Bir komutu kendi systemd birimi olarak başlatır (uwsm)
    function run(args) {
        Quickshell.execDetached(["uwsm-app", "--"].concat(args));
    }

    // TUI uygulamasını yüzen terminal penceresinde açar
    function tui(title, args) {
        run(["footclient", "-a", "dot.float", "-T", title].concat(args));
    }
}
