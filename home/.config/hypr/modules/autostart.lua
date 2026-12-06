-- Otomatik başlatma
--
-- Uzun süre çalışan her şey (kabuk, pano, idle, duvar kağıdı, gece ışığı,
-- polkit, foot sunucusu) systemd kullanıcı servisi olarak uwsm ile başlar:
--   systemctl --user status kabuk hypridle hyprpaper ...
-- Böylece biri çökerse systemd yeniden başlatır ve Hyprland'i yavaşlatmaz.
--
-- Buraya yalnızca oturum başına bir kez çalışması gereken kısa işleri koy.

hl.on("hyprland.start", function()
    -- GTK uygulamaları için koyu/açık tema tercihini temadan uygula
    hl.exec_cmd("dot theme --apply-gtk")
end)
