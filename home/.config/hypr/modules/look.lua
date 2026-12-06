-- Görünüm: boşluklar, kenarlık, blur, gölge, animasyonlar.
-- Renkler tema dosyasından gelir (hyprland.lua içinde uygulanır).
-- Performans notu: blur 'xray' ve 'new_optimizations' ile ucuzlatıldı,
-- animasyonlar kısa tutuldu.

hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,
        border_size = 2,
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
        },

        blur = {
            enabled  = true,
            size     = 5,
            passes   = 2,
            vibrancy = 0.17,
            new_optimizations = true,
            xray     = true, -- yüzen pencerelerin blur'u arkadaki pencereleri yok sayar: çok daha ucuz
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        vrr                      = 2,    -- yalnızca tam ekranda VRR (oyun/video)
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
        enable_swallow           = true, -- terminalden açılan GUI, terminalin yerini alır
        swallow_regex            = "^(foot|footclient)$",
    },

    cursor = {
        hide_on_key_press = true,
    },
})

-- Kısa ve sade animasyonlar
hl.curve("snappy",   { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("smooth",   { type = "bezier", points = { {0.25, 1},   {0.5, 1}    } })
hl.curve("linear",   { type = "bezier", points = { {0, 0},      {1, 1}      } })

hl.animation({ leaf = "global",      enabled = true, speed = 8,   bezier = "default" })
hl.animation({ leaf = "windows",     enabled = true, speed = 3.5, bezier = "snappy" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3.5, bezier = "snappy", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "linear", style = "popin 90%" })
hl.animation({ leaf = "border",      enabled = true, speed = 5,   bezier = "smooth" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3,   bezier = "smooth" })
hl.animation({ leaf = "layers",      enabled = true, speed = 3,   bezier = "smooth", style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3,   bezier = "smooth", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "smooth", style = "slidevert" })
