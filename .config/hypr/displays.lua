-- Monitors. List them and their modes with: hyprctl monitors all
-- https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.env("GDK_SCALE", "1")

-- Any display without its own rule goes to the right of the others.
hl.monitor({ output = "", mode = "preferred", position = "auto-right", scale = 1 })

-- The Lenovo sits above the laptop panel, centred. Omarchy turns the laptop
-- panel off when the lid closes (through its toggles, loaded in hyprland.lua).
hl.monitor({ output = "desc:Lenovo Group Limited LEN C32qc-20 0x33524146", mode = "2560x1440@74.78", position = "0x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "320x1440", scale = 1 })
