# dotfiles: Arch Linux + Hyprland

Hafif, hızlı ve tek elden yönetilen bir masaüstü. Üç ilkeye göre hazırlandı:

1. **Her iş için tek araç.** Aynı işi yapan iki program kurulmaz (htop + btop, mako + swaync gibi).
2. **Kendi yazdıklarımız + en iyi hazır araçlar.** Masaüstü kabuğu, tema sistemi, prompt ve yönetim aracı bu repoda sıfırdan yazıldı. Terminal ve editör gibi yıllar süren işler için en optimize hazır araçlar seçildi.
3. **Arka planda sıfır israf.** Uzun çalışan her şey systemd kullanıcı servisi olarak çalışır. Ağır GUI ayar programları yerine TUI araçları kullanılır.

---

## Bu repoda sıfırdan yazılanlar

| Bileşen | Yer | Neyin yerini alıyor |
|---|---|---|
| **kabuk**: masaüstü kabuğu (Quickshell/QML) | `home/.config/quickshell/kabuk/` | waybar + rofi/fuzzel + mako/swaync + swayosd + wlogout + cliphist arayüzü |
| ├ Bar | `Bar.qml`, `Workspaces.qml`, `Network.qml`, `Volume.qml`, `Battery.qml`, `Tray.qml` | waybar |
| ├ Uygulama başlatıcı + pano geçmişi | `Launcher.qml` (kendi bulanık arama algoritması, sık kullanılanları öne alır) | rofi / fuzzel / walker |
| ├ Bildirim sunucusu | `Notifications.qml` (D-Bus `org.freedesktop.Notifications`) | mako / dunst / swaync |
| ├ OSD (ses/parlaklık göstergesi) | `Osd.qml` | swayosd |
| └ Güç menüsü | `PowerMenu.qml` | wlogout |
| **Tema sistemi** | `themes/*.sh` + `dot theme` | pywal / wallust |
| **Prompt** | `home/.config/fish/functions/fish_prompt.fish` | starship (her komutta ayrı süreç başlatmaz) |
| **dot** yönetim aracı | `home/.local/bin/dot` | — |
| Yardımcı scriptler | `dot-screenshot`, `dot-record`, `dot-brightness`, `dot-nightlight`, `dot-powerprofile` | grimblast, hyprshot vb. |

Tema değiştirince (`dot theme orman`) kabuk, Hyprland kenarlıkları, kilit ekranı, **açık terminaller** (OSC kaçış kodlarıyla, yeniden başlatmadan), fish renkleri, helix, GTK ve duvar kağıdı birlikte değişir.

## Seçilen araçlar ve nedenleri

| İş | Seçim | Neden |
|---|---|---|
| Oturum | **uwsm** (ekran yöneticisi yok, tty1'den otomatik) | Her uygulama ayrı systemd birimi olur, düzgün kapanır. Ekran yöneticisi RAM'de durmaz |
| AUR | **paru** (`paru-bin`) | Rust ile yazılmış, derleme beklemeden kurulur. `yay` yazınca da paru çalışır |
| Terminal | **foot** (sunucu modu) | Wayland'e özgü, en düşük gecikmeli ve en az bellek kullanan terminal. footclient ~5 ms'de açılır |
| Kabuk (shell) | **fish** + kendi prompt'umuz | Ayar gerektirmeden otomatik tamamlama ve öneri |
| Editör | **helix** | LSP ve tree-sitter hazır gelir, eklenti kurmak gerekmez |
| Dosya yöneticisi | **yazi** (`SUPER+E`, terminalde `y`) | Rust ile yazılmış, asenkron çalışır, önizlemeleri hızlı |
| Ses | PipeWire + **wiremix** | pavucontrol yerine TUI (`pavucontrol` isteyen uygulamalar yönlendirilir) |
| Bluetooth | **bluetui** | blueman yerine TUI, arka planda süreç bırakmaz |
| Ağ | NetworkManager + **iwd** arka ucu + nmtui | iwd taramayı hızlandırır. NetworkManager VPN desteğini korur ve bar'daki ağ göstergesi onu kullanır |
| Video | **mpv** (Vulkan, `gpu-next`, donanım çözme) | |
| Resim / PDF | **imv** / **zathura** | Çok hafif |
| Ekran görüntüsü | grim + slurp + **satty** | |
| Ekran kaydı | **gpu-screen-recorder** | Kodlamayı GPU yapar, CPU yükü neredeyse sıfır |
| Kilit / boşta / duvar kağıdı / gece ışığı | hyprlock / hypridle / hyprpaper / hyprsunset | Hyprland'in kendi ekosistemi |
| Git | **delta** (diff), **difftastic** (`git dft`), **lazygit** | |
| CLI | eza, bat, fd, ripgrep, fzf, zoxide, **atuin**, dust, duf, sd, procs, btop, ouch, xh, jaq, tealdeer | |
| Rust | **mold** linker + **sccache** + cargo-binstall + bacon + nextest | Link süresi kat kat kısalır, derlemeler projeler arasında önbelleklenir |
| Diğer diller | **mise** (sürüm yönetimi), **uv** (Python) | nvm, pyenv ve pip'in yerini alır |

### Sistem optimizasyonları (`./install.sh system`)
- **pacman:** 10 paralel indirme, renkli çıktı
- **makepkg:** `-j$(nproc)`, `-march=native`, debug paketi yok, çok çekirdekli zstd sıkıştırma (AUR derlemeleri çok daha hızlı)
- **zram:** diske swap yerine RAM'in yarısı kadar sıkıştırılmış swap. sysctl değerleri ArchWiki'deki zram önerileriyle aynı
- **systemd-oomd:** bellek dolunca sistem donmaz
- **fstrim.timer**, **paccache.timer**, **power-profiles-daemon**
- **İsteğe bağlı:** `--cachyos`, x86-64-v3/v4 için optimize edilmiş CachyOS paket repolarını ekler

## Kurulum

Temiz bir Arch kurulumundan sonra normal kullanıcıyla:

```bash
git clone <bu-repo> ~/dotfiles
```

```bash
cd ~/dotfiles && ./install.sh
```

Ardından oturumu kapatıp **tty1'den** giriş yap; Hyprland kendiliğinden açılır.

Adımlar tek tek de çalıştırılabilir: `./install.sh pacman paru packages system dotfiles user theme`. Seçenekler:
- `--cachyos`: CachyOS repolarını ekler
- `--no-iwd`: Wi-Fi'yi wpa_supplicant ile bırakır

Config dosyaları GNU Stow ile **symlink** olarak bağlanır. Repoda bir dosyayı düzenlediğinde değişiklik hemen geçerli olur. Kurulum, var olan çakışan dosyaları `~/.dotfiles-yedek/<tarih>/` altına taşır.

**Makineye özel ayarlar** repoya girmez:
- `~/.config/hypr/custom.lua`: monitörler, klavye düzeni, ek kısayollar (en son yüklenir)
- `~/.config/git/local`: git adın ve e-postan

## dot komutu

```
dot theme [isim]        temayı uygula (isimsiz: listele) → gece, orman, gun
dot wallpaper <dosya>   kendi duvar kağıdın (--reset: temanınkine dön)
dot update              repo + paketleri güncelle, config'leri yeniden bağla
dot reload              Hyprland + kabuğu yeniden yükle
dot keys                kısayolları listele
dot doctor              eksik paket / çalışmayan servis / config hatası kontrolü
dot edit                repoyu helix'te aç
```

Yeni tema eklemek için `themes/gece.sh` dosyasını kopyalayıp renkleri değiştirmen yeterli.

## Kısayollar

| Tuş | İş |
|---|---|
| `SUPER + Enter` | Terminal |
| `SUPER + Space` | Uygulama başlatıcı (`Tab` ile pano moduna geçer) |
| `SUPER + V` | Pano geçmişi |
| `SUPER + E` | Dosyalar (yazi) |
| `SUPER + SHIFT + Enter` | Helix |
| `SUPER + G` | lazygit |
| `SUPER + Escape` | Güç menüsü |
| `SUPER + ALT + L` | Kilitle |
| `SUPER + ALT + M / B / W / T` | Ses / Bluetooth / Wi-Fi / Sistem izleyici |
| `SUPER + Q` | Pencereyi kapat |
| `SUPER + F` / `SUPER + M` | Tam ekran / Büyüt |
| `SUPER + T` | Yüzen ↔ döşeli |
| `SUPER + O` | Bölme yönünü çevir |
| `SUPER + W`, `SUPER + Tab` | Sekmeli grup / gruptaki sonraki pencere |
| `SUPER + ←↑↓→` veya `h j k l` | Odak |
| `SUPER + SHIFT + yön` | Pencereyi taşı |
| `SUPER + CTRL + yön` | Boyutlandır |
| `SUPER + 1..0` | Çalışma alanı (`SHIFT`: pencereyi taşı, `ALT`: taşı ama orada kal) |
| `SUPER + S` | Karalama alanı (scratchpad) |
| `Print` / `SHIFT + Print` / `SUPER + Print` | Alan / tüm ekran / alan + satty ile düzenle |
| `SUPER + SHIFT + R` | Ekran kaydı başlat/durdur |
| `SUPER + SHIFT + C` | Renk seçici |
| `SUPER + N` / `SUPER + SHIFT + N` | Bildirimleri kapat / rahatsız etme modu |
| `SUPER + ALT + N` | Gece ışığı |

Klavye düzeni **Türkçe Q**, Caps Lock **Escape** olarak ayarlı (`modules/input.lua`).

Fish kısaltmaları: `ll`, `la`, `lt`, `y` (yazi), `z` (zoxide), `lg`, `gs`, `gd`, `gl`, `uz`/`zp` (ouch), `psg`, `up` (dot update), `cb`/`cr`/`ct`/`cw` (cargo).

## Dizin yapısı

```
dotfiles/
├── install.sh                 kurulum (idempotent, adım adım çalıştırılabilir)
├── packages/*.txt             paket listeleri (core, desktop, cli, dev)
├── system/etc/                /etc'ye kopyalanan dosyalar (makepkg, zram, sysctl, NetworkManager)
├── themes/*.sh                renk paletleri
└── home/                      stow ile ~'e bağlanır
    ├── .config/hypr/          Hyprland (Lua) + hyprlock/idle/paper/sunset
    │   └── modules/           monitors, look, input, binds, rules, autostart, apps
    ├── .config/quickshell/kabuk/   kendi masaüstü kabuğumuz
    ├── .config/fish/          kabuk, kısaltmalar, prompt
    ├── .config/{foot,helix,yazi,git,mpv,...}
    ├── .config/systemd/user/  kabuk.service, cliphist.service
    ├── .cargo/config.toml     mold + sccache
    └── .local/bin/            dot ve yardımcı scriptler
```

## Yol haritası: daha fazlasını sıfırdan yazmak

Kendi araçlarını yazmaya devam etmek istersen, önerilen sıra şöyle. Her adımda değiştirdiğin parça tek bir yerde olduğu için sistemin geri kalanı bozulmaz.

1. **kabuk'u genişlet:** takvim paneli, medya oynatıcı kontrolü (`Quickshell.Services.Mpris`), Wi-Fi/Bluetooth panelleri (`Quickshell.Networking`, `Quickshell.Bluetooth`). Bunları eklersen nmtui ve bluetui de gereksiz hale gelir.
2. **Kilit ekranı:** Quickshell'in `WlSessionLock` ve `PamContext` türleriyle hyprlock'un yerini alabilir.
3. **Ekran görüntüsü aracı:** `wlr-screencopy` protokolüyle, Rust ve `smithay-client-toolkit` kullanarak.
4. **TUI dosya yöneticisi:** Rust + `ratatui`. yazi'nin yerine geçer.
5. **Terminal emülatörü:** PTY + VT ayrıştırıcı + FreeType/HarfBuzz ile çizim. En büyük ve en öğretici proje bu; foot'un yerine geçer.

## Notlar

- Hyprland **0.55+** gerekir: config yeni **Lua** formatında (`hyprland.lua`). Değişiklikten sonra `hyprctl configerrors` ile kontrol et.
- Bu repo gerçek bir Arch + Hyprland makinesinde henüz denenmedi. Hyprland Lua config'i sahte bir API ortamında, scriptler shellcheck ile, QML ve fish dosyaları sözdizimi açısından doğrulandı. İlk açılıştan sonra `dot doctor` çalıştır.
- foot renkleri `[colors-dark]` bölümünü kullanır (foot 1.22+).
