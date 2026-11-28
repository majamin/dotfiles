-- Environment for the session and everything started from it.

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Prefer Wayland in every toolkit.
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Screen sharing (portals) looks for these.
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.env("XCOMPOSEFILE", os.getenv("HOME") .. "/.XCompose")

-- Omarchy's commands (bar, menus, OSD) need OMARCHY_PATH and its bin folder.
-- Keybinds don't see `hyprctl setenv`, so these are set here.
local omarchy = os.getenv("OMARCHY_PATH") or "/usr/share/omarchy"
hl.env("OMARCHY_PATH", omarchy)
local bin = omarchy .. "/bin"
local path = { bin }
for entry in (os.getenv("PATH") or "/usr/local/bin:/usr/bin"):gmatch("[^:]+") do
  if entry ~= bin then
    table.insert(path, entry)
  end
end
hl.env("PATH", table.concat(path, ":"))

hl.config({
  xwayland = { force_zero_scaling = true },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})
