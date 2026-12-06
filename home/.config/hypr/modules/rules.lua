-- Pencere ve katman kuralları

-- Uygulamaların kendi kendine "büyütme" isteklerini yok say
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Tam ekran bir pencere varken (video, oyun) ekran kararmasın / kilitlenmesin
hl.window_rule({
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})

-- dot.float: sistem panelleri (wiremix, bluetui, nmtui, btop) ortada yüzer
hl.window_rule({
    name  = "dot-float",
    match = { class = "^dot\\.float$" },
    float  = true,
    size   = { "monitor_w * 0.55", "monitor_h * 0.6" },
    center = true,
})

-- Sık kullanılan diyaloglar
hl.window_rule({
    name  = "float-dialogs",
    match = { class = "^(xdg-desktop-portal-gtk|com\\.gabm\\.satty|hyprland-share-picker|org\\.gnome\\.Calculator)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name  = "float-modal",
    match = { modal = true },
    float  = true,
    center = true,
})

-- Resim içinde resim: sağ alt köşede, tüm çalışma alanlarında görünür
hl.window_rule({
    name  = "pip",
    match = { title = "^([Pp]icture[- ]in[- ][Pp]icture)$" },
    float = true,
    pin   = true,
    keep_aspect_ratio = true,
    size  = { "monitor_w * 0.25", "monitor_h * 0.25" },
    move  = { "monitor_w - window_w - 24", "monitor_h - window_h - 24" },
})

-- Medya oynatıcılar tam opak kalsın, VRR/tearing dostu
hl.window_rule({
    name  = "media-opaque",
    match = { class = "^(mpv|imv)$" },
    opaque = true,
})

-- XWayland sürükle-bırak düzeltmesi (resmi örnek config'ten)
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class = "^$", title = "^$",
        xwayland = true, float = true, fullscreen = false, pin = false,
    },
    no_focus = true,
})

-- Kendi kabuğumuzun katmanları (bar, başlatıcı, OSD, bildirim) için blur
hl.layer_rule({
    name  = "kabuk-blur",
    match = { namespace = "^kabuk-.*" },
    blur  = true,
    ignore_alpha = 0.3,
})

-- Ekran görüntüsü seçimi (slurp) animasyonsuz olsun ki görüntüye girmesin
hl.layer_rule({
    name  = "selection-no-anim",
    match = { namespace = "^(selection|hyprpicker)$" },
    no_anim = true,
})
