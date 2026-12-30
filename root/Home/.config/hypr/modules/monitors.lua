hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1200@60",
    position = "0x0",
    scale    = 1,
})

hl.monitor({
    output   = "HDMI-A-1",   -- the TV
    mode     = "preferred",  -- the mode the TV says it likes best
    position = "auto",
    scale    = 1,            -- same scale as the laptop screen
    mirror   = "eDP-1",      -- copy the laptop instead of extending it
})
