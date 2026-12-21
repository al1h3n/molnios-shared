-- Monitors: named rules first, then "" = any other output (laptop eDP-1, new
-- screens) at its best mode, auto scale, right of the others.
-- Live changes: menu -> Scale/Resolution (any monitor), or hyprmoncfg.
hl.monitor({
    output   = "DP-1",
    mode     = "highres@highrr",
    position = "0x0",
    scale    = "1.25"
})
hl.monitor({
    output   = "",
    mode     = "highres@highrr",
    position = "auto",
    scale    = "auto"
})
hl.config({
    xwayland = {
        force_zero_scaling = true
    },
})

-- General (tearing), debug (vfr).
hl.config({
    general = { allow_tearing = true },
    debug = { vfr = 1 },
    -- Don't auto-switch the monitor to HDR when a fullscreen app requests it.
    render = { cm_auto_hdr = 0 },
})