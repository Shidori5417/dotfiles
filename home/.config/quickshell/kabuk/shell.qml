//@ pragma UseQApplication
import QtQuick
import Quickshell

// kabuk: dotfiles'ın kendi masaüstü kabuğu
//   Bar          -> her monitörde üst bar
//   Launcher     -> uygulama başlatıcı + pano geçmişi   (qs -c kabuk ipc call launcher toggle|clipboard)
//   Notifications-> bildirim sunucusu ve açılır kutular  (qs -c kabuk ipc call notifs dismissAll|toggleDnd)
//   Osd          -> ses/parlaklık göstergesi             (qs -c kabuk ipc call osd brightness 40)
//   PowerMenu    -> güç menüsü                           (qs -c kabuk ipc call power toggle)
ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Launcher {}
    Notifications {}
    Osd {}
    PowerMenu {}
}
