-- Keyboard, touchpad, mouse and TrackPoint.
-- https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_options = "caps:swapescape,compose:ralt",
    kb_rules = "",
    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,

    follow_mouse = 1,
    sensitivity = 0.5,
    accel_profile = "adaptive",

    touchpad = {
      natural_scroll = true,
      clickfinger_behavior = true, -- two-finger click is right-click
      scroll_factor = 0.8,
      disable_while_typing = false,
      drag_3fg = 1, -- drag with three fingers
    },
  },
  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
})

-- TrackPoint: drop the global +0.5 sensitivity boost, which magnifies its sideways pull.
hl.device({ name = "tpps/2-elan-trackpoint", sensitivity = 0.3, accel_profile = "adaptive" })

-- Touchpad scroll speed inside terminals.
hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, scroll_touchpad = 0.2 })
hl.window_rule({ match = { class = "(Alacritty|kitty)" }, scroll_touchpad = 1.5 })
hl.window_rule({ match = { class = "foot" }, scroll_touchpad = 2.0 })
