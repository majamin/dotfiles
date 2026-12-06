-- Window and layer rules. Find a window's class with: hyprctl clients
-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/

local function rule(match, props)
  props.match = type(match) == "string" and { class = match } or match
  hl.window_rule(props)
end

-- Technical fixes ------------------------------------------------------------

-- Apps can't force themselves maximised.
rule(".*", { suppress_event = "maximize" })

-- No title bars. Omarchy's workspace layouts give every floating window one.
rule(".*", { ["hyprbars:no_bar"] = true })

-- Blank, invisible XWayland popups can't take focus.
rule({ class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, { no_focus = true })

-- No open/close animation on the bar, menus, screenshot selection or wallpaper.
hl.layer_rule({ match = { namespace = "omarchy-bar" }, no_anim = true, animation = "none" })
hl.layer_rule({
  match = { namespace = "^(omarchy-menu|omarchy-image-selector|omarchy-emojis|omarchy-clipboard|omarchy-keyboard-panel|omarchy-osd|omarchy-reminders|omarchy-network-qr|omarchy-dock|omarchy-dock-apps)$" },
  no_anim = true,
  animation = "none",
})
hl.layer_rule({ match = { namespace = "^(omarchy-background|owe-background)$" }, no_anim = true, animation = "none" })
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true, animation = "none" })
hl.layer_rule({ match = { namespace = "^omasnap$" }, no_anim = true, animation = "none" })

-- Omarchy's screensaver (started by omarchy-screensaver-dbus) runs fullscreen out of sight.
rule("org.omarchy.screensaver", { fullscreen = true, float = true, animation = "slide", workspace = "special:screensaver silent" })

-- Windows tagged by Omarchy commands: SUPER+O pop-out, and "keep the screen awake".
rule({ tag = "pop" }, { rounding = 8 })
rule({ tag = "noidle" }, { idle_inhibit = "always" })

-- Dialogs and small tools float in the centre ---------------------------------

rule({ tag = "floating-window" }, { float = true, center = true, size = { 875, 600 } })
rule("(org.omarchy.btop|org.omarchy.terminal|org.omarchy.bash|org.codeberg.dnkl.foot|org.gnome.NautilusPreviewer|org.gnome.Papers|Omarchy|About|TUI.float|[Nn]sxiv)", { tag = "+floating-window" })
rule("xdg-desktop-portal-gtk", { tag = "+floating-window" })
rule({
  class = "(sublime_text|DesktopEditors|org.gnome.Nautilus)",
  title = "^(Open.*Files?|Open [F|f]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to [open|save].*|[C|c]hoose.*)",
}, { tag = "+floating-window" })
rule({ class = "^org\\.inkscape\\.Inkscape$", title = "^Select file to (import|open|save to|save a copy to)$" }, { tag = "+floating-window" })
rule("org.omarchy.about", { float = true, center = true, size = { 920, 480 } })
rule("omacalc", { float = true })
rule("org.omarchy.bc", { float = true, center = true, size = { 640, 420 } })

-- mpv floats in the centre. mpv sizes itself (autofit=33% in mpv.conf, a
-- third of the screen's width, height from the video), and resizing keeps
-- the aspect ratio.
rule("mpv", { pin = true, float = true, center = true, keep_aspect_ratio = true, idle_inhibit = "always" })

rule("org.pwmt.zathura", { float = true, center = true })

-- Firefox picture-in-picture floats on top on every workspace, centred, at a
-- third of the screen's width in 16:9. The shape isn't locked, so a video of
-- another shape can be fitted by dragging the window.
rule({ class = "firefox", title = "^Picture-in-Picture$" }, {
  float = true,
  pin = true,
  center = true,
  size = { "(monitor_w*0.33)", "(monitor_w*0.33*9/16)" },
})

-- Games and streaming ---------------------------------------------------------

rule("com.libretro.RetroArch", { fullscreen = true, idle_inhibit = "fullscreen" })
rule("com.moonlight_stream.Moonlight", { fullscreen = true, idle_inhibit = "fullscreen" })

-- Unity ---------------------------------------------------------------------

-- Unity popups fade the moment the mouse wanders off.
rule("^(Unityhub-unity-editor.*)$", { no_follow_mouse = true })
-- Untitled Unity popups (like the recompile progress window) shouldn't grab focus.
rule({ class = "^(Unityhub-unity-editor.*)$", title = "^(unityhub-unity-editor.*)$" }, { no_initial_focus = true })
