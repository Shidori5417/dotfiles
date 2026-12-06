-- Monitörler: varsayılan olarak her ekran en iyi çözünürlük/ölçekte otomatik.
-- Kendi monitörlerini ~/.config/hypr/custom.lua içinde tanımla, örnek:
--
--   hl.monitor({ output = "DP-1",  mode = "2560x1440@165", position = "0x0",    scale = 1 })
--   hl.monitor({ output = "eDP-1", mode = "preferred",     position = "2560x0", scale = 1.25 })
--
-- Monitör adlarını görmek için:  hyprctl monitors

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
