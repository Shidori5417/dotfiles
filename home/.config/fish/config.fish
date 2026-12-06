# tty1'de giriş yapınca Hyprland'i uwsm ile başlat (ekran yöneticisi gerekmez)
if status is-login; and test (tty) = /dev/tty1; and uwsm check may-start
    exec uwsm start hyprland.desktop
end

status is-interactive; or return

set -g fish_greeting
set -g fish_key_bindings fish_default_key_bindings
