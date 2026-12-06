-- dotfiles: Hyprland ana config (Hyprland 0.55+ Lua formatı)
--
-- Config parçalara bölündü; her modül ./modules/ altında.
-- Değiştirdikten sonra:  hyprctl reload  ve hata kontrolü için:  hyprctl configerrors
--
-- Makineye özel ayarlar (monitör, klavye vb.) için ~/.config/hypr/custom.lua
-- oluştur. Bu dosya repoda değildir, en son yüklenir ve her şeyi ezebilir.

require("modules.monitors")
require("modules.look")
require("modules.input")
require("modules.binds")
require("modules.rules")
require("modules.autostart")

-- Tema renkleri: `dot theme <isim>` tarafından üretilir
local theme_file = os.getenv("HOME") .. "/.config/dot/current/hypr.lua"
local ok, theme = pcall(dofile, theme_file)
if ok and type(theme) == "table" then
    hl.config({
        general = {
            col = {
                active_border   = theme.active_border,
                inactive_border = theme.inactive_border,
            },
        },
        decoration = {
            shadow = { color = theme.shadow },
        },
    })
end

-- Makineye özel ayarlar (varsa)
pcall(require, "custom")
