-- Uygulamalar ve sık kullanılan komutlar.
-- Hepsi `uwsm-app` ile başlatılır: her uygulama kendi systemd birimi olur,
-- böylece oturum kapanınca düzgün kapanır, çökmesi Hyprland'i etkilemez.

local M = {}

local function app(cmd) return "uwsm-app -- " .. cmd end
M.app = app

-- foot sunucu modunda çalışır (foot-server.socket); footclient ~5ms'de açılır
M.terminal = app("footclient")

-- TUI uygulamalarını yüzen pencerede açar (rules.lua'da 'dot.float' sınıfı yakalanır)
function M.tui(title, cmd)
    return app(string.format("footclient -a dot.float -T '%s' %s", title, cmd))
end

-- Kendi masaüstü kabuğumuz (Quickshell config'i: ~/.config/quickshell/kabuk)
function M.kabuk(target, fn, ...)
    local args = table.concat({ ... }, " ")
    return string.format("qs -c kabuk ipc call %s %s %s", target, fn, args)
end

M.files    = app("footclient -a dot.yazi yazi")
M.editor   = app("footclient hx")
M.git      = app("footclient lazygit")
M.lock     = "loginctl lock-session"

return M
