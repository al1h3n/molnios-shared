-- Monitors
hl.monitor({
    output   = "DP-1",
    mode     = "highres@highrr",
    position = "0x0",
    scale    = "1.25"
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