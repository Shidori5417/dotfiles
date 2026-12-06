# Ortam: her fish oturumunda (giriş kabuğu dahil) yüklenir.
# Masaüstü oturumu değişkenleri ~/.config/uwsm/env içindedir.
fish_add_path -g ~/.local/bin ~/.cargo/bin

set -gx EDITOR hx
set -gx VISUAL hx
set -gx PAGER less
set -gx LESS -R
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -gx MANROFFOPT -c
