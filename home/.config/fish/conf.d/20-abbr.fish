# Kısaltmalar: yazınca açılır, geçmişe tam komut olarak kaydedilir
status is-interactive; or return

# Dosyalar
abbr -a ls  eza --group-directories-first --icons=auto
abbr -a ll  eza -l --git --group-directories-first --icons=auto
abbr -a la  eza -la --git --group-directories-first --icons=auto
abbr -a lt  eza --tree --level=2 --icons=auto
abbr -a cat bat
abbr -a df  duf
abbr -a du  dust
abbr -a ps  procs
abbr -a psg procs
abbr -a top btop
abbr -a uz  ouch decompress
abbr -a zp  ouch compress

# Git
abbr -a g   git
abbr -a gs  git status -sb
abbr -a gd  git diff
abbr -a gl  git lg
abbr -a gc  git commit
abbr -a gp  git push
abbr -a lg  lazygit

# Paketler
abbr -a yay paru
abbr -a up  dot update
abbr -a pi  paru -S
abbr -a pr  paru -Rns
abbr -a pq  paru -Ss

# Rust
abbr -a cb  cargo build
abbr -a cr  cargo run
abbr -a ct  cargo nextest run
abbr -a cw  bacon
