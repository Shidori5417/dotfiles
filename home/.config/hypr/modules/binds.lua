-- Kısayollar. Tam liste: `dot keys` veya `hyprctl binds`
local a = require("modules.apps")
local SUPER = "SUPER"

local function bind(keys, action, desc, flags)
    flags = flags or {}
    flags.description = desc
    hl.bind(keys, action, flags)
end
local exec = hl.dsp.exec_cmd

-- Uygulamalar ---------------------------------------------------------------
bind(SUPER .. " + Return",          exec(a.terminal),                       "Terminal")
bind(SUPER .. " + Space",           exec(a.kabuk("launcher", "toggle")),    "Uygulama başlatıcı")
bind(SUPER .. " + V",               exec(a.kabuk("launcher", "clipboard")), "Pano geçmişi")
bind(SUPER .. " + E",               exec(a.files),                          "Dosya yöneticisi (yazi)")
bind(SUPER .. " + SHIFT + Return",  exec(a.editor),                         "Editör (helix)")
bind(SUPER .. " + G",               exec(a.git),                            "Git (lazygit)")
bind(SUPER .. " + Escape",          exec(a.kabuk("power", "toggle")),       "Güç menüsü")
bind(SUPER .. " + ALT + L",         exec(a.lock),                           "Ekranı kilitle")

-- Sistem panelleri (yüzen TUI pencereleri)
bind(SUPER .. " + ALT + M", exec(a.tui("Ses", "wiremix")),        "Ses mikseri")
bind(SUPER .. " + ALT + B", exec(a.tui("Bluetooth", "bluetui")),  "Bluetooth")
bind(SUPER .. " + ALT + W", exec(a.tui("Ağ", "nmtui")),           "Wi-Fi / ağ")
bind(SUPER .. " + ALT + T", exec(a.tui("Sistem", "btop")),        "Sistem izleyici")

-- Ekran görüntüsü / kayıt / renk
bind("Print",                       exec("dot-screenshot region"),  "Alan seç → panoya + dosyaya")
bind("SHIFT + Print",               exec("dot-screenshot screen"),  "Tüm ekran → panoya + dosyaya")
bind(SUPER .. " + Print",           exec("dot-screenshot edit"),    "Alan seç → satty ile düzenle")
bind(SUPER .. " + SHIFT + R",       exec("dot-record"),             "Ekran kaydını başlat/durdur")
bind(SUPER .. " + SHIFT + C",       exec("hyprpicker -a"),          "Renk seçici (panoya)")

-- Bildirimler ve gece ışığı
bind(SUPER .. " + N",           exec(a.kabuk("notifs", "dismissAll")), "Bildirimleri kapat")
bind(SUPER .. " + SHIFT + N",   exec(a.kabuk("notifs", "toggleDnd")),  "Rahatsız etme modu")
bind(SUPER .. " + ALT + N",     exec("dot-nightlight"),                "Gece ışığı aç/kapat")

-- Pencereler ----------------------------------------------------------------
bind(SUPER .. " + Q",           hl.dsp.window.close(),                         "Pencereyi kapat")
bind(SUPER .. " + F",           hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Tam ekran")
bind(SUPER .. " + M",           hl.dsp.window.fullscreen({ mode = "maximized" }),  "Büyüt")
bind(SUPER .. " + T",           hl.dsp.window.float({ action = "toggle" }),    "Yüzen/döşeli")
bind(SUPER .. " + P",           hl.dsp.window.pseudo(),                        "Pseudo-tile")
bind(SUPER .. " + O",           hl.dsp.layout("togglesplit"),                  "Bölmeyi çevir")
bind(SUPER .. " + W",           hl.dsp.group.toggle(),                         "Sekmeli grup")
bind(SUPER .. " + Tab",         hl.dsp.group.next(),                           "Gruptaki sonraki")
bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, "Sonraki pencere")

-- Odak / taşıma / boyut: ok tuşları ve vim yönleri (h j k l)
local dirs = {
    { keys = { "left",  "h" }, dir = "left",  dx = -40, dy = 0 },
    { keys = { "right", "l" }, dir = "right", dx = 40,  dy = 0 },
    { keys = { "up",    "k" }, dir = "up",    dx = 0,   dy = -40 },
    { keys = { "down",  "j" }, dir = "down",  dx = 0,   dy = 40 },
}
for _, d in ipairs(dirs) do
    for _, key in ipairs(d.keys) do
        hl.bind(SUPER .. " + " .. key, hl.dsp.focus({ direction = d.dir }))
        hl.bind(SUPER .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }))
        hl.bind(SUPER .. " + CTRL + " .. key,
            hl.dsp.window.resize({ x = d.dx, y = d.dy, relative = true }), { repeating = true })
    end
end

-- Fare: SUPER + sol tık taşı, SUPER + sağ tık boyutlandır
hl.bind(SUPER .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(SUPER .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Çalışma alanları ----------------------------------------------------------
for i = 1, 10 do
    local key = i % 10
    hl.bind(SUPER .. " + " .. key,          hl.dsp.focus({ workspace = i }))
    hl.bind(SUPER .. " + SHIFT + " .. key,  hl.dsp.window.move({ workspace = i }))
    hl.bind(SUPER .. " + ALT + " .. key,    hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(SUPER .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(SUPER .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(SUPER .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(SUPER .. " + bracketleft",  hl.dsp.focus({ workspace = "e-1" }))

-- Karalama alanı (scratchpad)
bind(SUPER .. " + S",         hl.dsp.workspace.toggle_special("scratch"),            "Karalama alanı")
bind(SUPER .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:scratch" }), "Karalama alanına taşı")

-- Medya tuşları (kilit ekranında da çalışır). Ses OSD'si kabuk tarafından
-- PipeWire değişikliğinden otomatik gösterilir; parlaklık için dot-brightness.
local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        media)
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })
hl.bind("XF86MonBrightnessUp",   exec("dot-brightness +5%"), media)
hl.bind("XF86MonBrightnessDown", exec("dot-brightness 5%-"), media)
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
