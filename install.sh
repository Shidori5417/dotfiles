#!/usr/bin/env bash
# dotfiles kurulumu: Arch Linux + Hyprland
#
#   ./install.sh                 # bütün adımlar
#   ./install.sh dotfiles theme  # sadece verilen adımlar
#   ./install.sh --cachyos       # ek olarak CachyOS optimize repolarını ekler
#   ./install.sh --no-iwd        # Wi-Fi arka ucunu wpa_supplicant olarak bırakır
#
# Adımlar: pacman paru packages system dotfiles user theme
# Her adım tekrar çalıştırılabilir (idempotent).

set -euo pipefail

DOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ALL_STEPS=(pacman paru packages system dotfiles user theme)
CACHYOS=0
IWD=1
STEPS=()

for arg in "$@"; do
  case "$arg" in
    --cachyos) CACHYOS=1 ;;
    --no-iwd) IWD=0 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Bilinmeyen seçenek: $arg" >&2; exit 1 ;;
    *) STEPS+=("$arg") ;;
  esac
done
[[ ${#STEPS[@]} -eq 0 ]] && STEPS=("${ALL_STEPS[@]}")

c_info=$'\e[1;34m' c_ok=$'\e[1;32m' c_warn=$'\e[1;33m' c_off=$'\e[0m'
say()  { printf '%s==>%s %s\n' "$c_info" "$c_off" "$*"; }
ok()   { printf '%s  ✓%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '%s  !%s %s\n' "$c_warn" "$c_off" "$*"; }

[[ $EUID -eq 0 ]] && { echo "Root olarak değil, normal kullanıcı olarak çalıştır." >&2; exit 1; }
[[ -f /etc/arch-release ]] || { echo "Bu kurulum Arch Linux içindir." >&2; exit 1; }

# packages/*.txt dosyasından yorumları ve boş satırları ayıklar
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$DOT/packages/$1.txt"; }

# ---------------------------------------------------------------------------
step_pacman() {
  say "pacman ayarları (paralel indirme, renk)"
  local conf=/etc/pacman.conf
  sudo sed -i -E \
    -e 's/^#?ParallelDownloads.*/ParallelDownloads = 10/' \
    -e 's/^#Color$/Color/' \
    -e 's/^#VerbosePkgLists$/VerbosePkgLists/' "$conf"
  grep -q '^ILoveCandy' "$conf" || sudo sed -i '/^ParallelDownloads/a ILoveCandy' "$conf"
  ok "pacman.conf güncellendi"

  if [[ $CACHYOS -eq 1 ]]; then
    say "CachyOS repoları ekleniyor (x86-64-v3/v4 optimize paketler)"
    local tmp; tmp="$(mktemp -d)"
    curl -fsSL https://mirror.cachyos.org/cachyos-repo.tar.xz | tar -xJ -C "$tmp"
    (cd "$tmp/cachyos-repo" && sudo ./cachyos-repo.sh)
    rm -rf "$tmp"
  fi

  sudo pacman -Syu --needed --noconfirm base-devel git
}

step_paru() {
  if command -v paru >/dev/null; then ok "paru zaten kurulu"; return; fi
  say "paru kuruluyor (önceden derlenmiş paru-bin)"
  local tmp; tmp="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
  (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
  rm -rf "$tmp"
  ok "paru kuruldu"
}

step_packages() {
  say "Paketler kuruluyor (resmi repo + AUR, tek komutla paru)"
  local pkgs=()
  for list in core desktop cli dev; do
    mapfile -t -O "${#pkgs[@]}" pkgs < <(read_list "$list")
  done
  paru -S --needed --noconfirm "${pkgs[@]}"
  ok "${#pkgs[@]} paket hazır"
}

step_system() {
  say "Sistem ayarları (makepkg, zram, sysctl, servisler)"
  sudo install -Dm644 "$DOT/system/etc/makepkg.conf.d/dot.conf" /etc/makepkg.conf.d/dot.conf
  sudo install -Dm644 "$DOT/system/etc/systemd/zram-generator.conf" /etc/systemd/zram-generator.conf
  sudo install -Dm644 "$DOT/system/etc/sysctl.d/99-dot.conf" /etc/sysctl.d/99-dot.conf
  if [[ $IWD -eq 1 ]]; then
    sudo install -Dm644 "$DOT/system/etc/NetworkManager/conf.d/wifi-backend.conf" \
      /etc/NetworkManager/conf.d/wifi-backend.conf
    warn "Wi-Fi arka ucu iwd yapıldı; yeniden başlatınca geçerli olur."
  else
    local backend=/etc/NetworkManager/conf.d/wifi-backend.conf
    if [[ -f $backend && ! -L $backend ]] && cmp -s "$DOT/system/etc/NetworkManager/conf.d/wifi-backend.conf" "$backend"; then
      sudo rm -- "$backend"
    fi
  fi
  sudo sysctl --system >/dev/null
  sudo systemctl daemon-reload

  local units=(NetworkManager.service bluetooth.service power-profiles-daemon.service
               systemd-oomd.service fstrim.timer paccache.timer)
  for u in "${units[@]}"; do
    sudo systemctl enable "$u" >/dev/null 2>&1 && ok "$u" || warn "$u etkinleştirilemedi"
  done
}

step_dotfiles() {
  say "Config dosyaları bağlanıyor (GNU Stow)"
  local backup moved=0
  backup="$HOME/.dotfiles-yedek/$(date +%Y%m%d-%H%M%S)"
  # Çakışan (bize ait olmayan) dosyaları yedekle
  while IFS= read -r -d '' src; do
    local rel="${src#"$DOT/home/"}" dst="$HOME/${src#"$DOT/home/"}"
    if [[ -e $dst || -L $dst ]] && [[ "$(readlink -f "$dst")" != "$src" ]]; then
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$dst" "$backup/$rel"
      moved=$((moved + 1))
    fi
  done < <(find "$DOT/home" -type f -print0)
  [[ $moved -gt 0 ]] && warn "$moved dosya yedeklendi: $backup"

  stow --no-folding --restow --dir "$DOT" --target "$HOME" home
  ok "Config dosyaları bağlandı"
}

step_user() {
  say "Kullanıcı ayarları"
  if [[ "$(getent passwd "$USER" | cut -d: -f7)" != */fish ]]; then
    chsh -s /usr/bin/fish && ok "Varsayılan kabuk: fish"
  fi
  xdg-user-dirs-update
  command -v rustup >/dev/null && { rustup default stable >/dev/null 2>&1 || true; }
  command -v tldr >/dev/null && { tldr --update >/dev/null 2>&1 || true; }
  command -v bat >/dev/null && { bat cache --build >/dev/null 2>&1 || true; }

  systemctl --user daemon-reload
  # Oturum servisleri: uwsm ile graphical-session.target'a bağlı çalışırlar
  local units=(kabuk.service cliphist.service foot-server.socket hyprpolkitagent.service
               hypridle.service hyprpaper.service hyprsunset.service)
  for u in "${units[@]}"; do
    systemctl --user enable "$u" >/dev/null 2>&1 && ok "$u" || warn "$u etkinleştirilemedi"
  done
}

step_theme() {
  say "Tema uygulanıyor"
  "$HOME/.local/bin/dot" theme "$(cat "$HOME/.config/dot/theme-name" 2>/dev/null || echo gece)"
}

# ---------------------------------------------------------------------------
for s in "${STEPS[@]}"; do
  if declare -F "step_$s" >/dev/null; then "step_$s"
  else echo "Bilinmeyen adım: $s (geçerli: ${ALL_STEPS[*]})" >&2; exit 1; fi
done

say "Bitti. Oturumu kapatıp tty1'den giriş yap; Hyprland uwsm ile otomatik açılır."
