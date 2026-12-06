# Etkileşimli araç entegrasyonları
status is-interactive; or return

# Tema renkleri (dot theme tarafından üretilir)
test -f ~/.config/dot/current/colors.fish; and source ~/.config/dot/current/colors.fish

# fzf: Ctrl+T dosya, Alt+C klasör (Ctrl+R'yi aşağıda atuin devralır)
command -q fzf; and fzf --fish | source
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --exclude .git'
set -gx FZF_DEFAULT_OPTS '--height 40% --layout reverse --border rounded --info inline-right'

command -q zoxide; and zoxide init fish | source          # z <isim>, zi (etkileşimli)
command -q atuin; and atuin init fish | source            # Ctrl+R, yukarı ok: geçmiş araması
command -q mise; and mise activate fish | source          # proje bazlı node/python/go sürümleri
