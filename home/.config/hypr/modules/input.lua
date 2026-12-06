-- Klavye, fare, touchpad ve hareketler

hl.config({
    input = {
        kb_layout  = "tr",
        kb_options = "caps:escape", -- Caps Lock = Escape (helix/terminal için çok rahat)
        numlock_by_default = true,
        repeat_rate  = 40,
        repeat_delay = 300,

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
        },
    },

    binds = {
        workspace_back_and_forth = 1, -- aynı çalışma alanı tuşuna tekrar basınca öncekine dön
    },
})

-- Touchpad: 3 parmak yatay kaydırma ile çalışma alanı değiştir
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
