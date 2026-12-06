# dotfiles'ın kendi prompt'u: harici program (starship vb.) çalıştırmaz.
#
#   ~/k/dotfiles  main*            3.2s
#   ❯
function fish_prompt
    set -l last_status $status
    set -q dot_c_accent; or set -g dot_c_accent blue
    set -q dot_c_accent2; or set -g dot_c_accent2 magenta
    set -q dot_c_muted; or set -g dot_c_muted brblack
    set -q dot_c_green; or set -g dot_c_green green
    set -q dot_c_red; or set -g dot_c_red red
    set -q dot_c_yellow; or set -g dot_c_yellow yellow

    echo
    # SSH ile bağlıysak makine adını göster
    if set -q SSH_TTY
        set_color $dot_c_yellow
        echo -n (prompt_hostname)" "
    end

    set_color --bold $dot_c_accent
    echo -n (prompt_pwd --dir-length 1 --full-length-dirs 2)
    set_color normal

    # Git dalı ve kirli durum
    set -l branch (command git symbolic-ref --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
    if test -n "$branch"
        set_color $dot_c_accent2
        echo -n "  $branch"
        if test -n "$(command git status --porcelain --untracked-files=no --ignore-submodules=dirty 2>/dev/null | head -c1)"
            set_color $dot_c_yellow
            echo -n "*"
        end
        set_color normal
    end

    # Uzun süren komutlar
    if test $CMD_DURATION -gt 2000
        set_color $dot_c_muted
        printf "  %.1fs" (math $CMD_DURATION / 1000)
        set_color normal
    end

    # Arka plan işleri
    set -l njobs (count (jobs -p 2>/dev/null))
    if test $njobs -gt 0
        set_color $dot_c_muted
        echo -n "  ⚙$njobs"
        set_color normal
    end

    echo
    if test $last_status -eq 0
        set_color $dot_c_green
    else
        set_color $dot_c_red
    end
    echo -n "❯ "
    set_color normal
end
