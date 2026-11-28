-- Programs started with the session.

local function app(command)
  return "uwsm-app -- " .. command
end

hl.on("hyprland.start", function()
  -- Set systemd and D-Bus activation variables first, or apps start slowly.
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  -- Omarchy's bar, menus, notifications, OSD and lock screen.
  hl.exec_cmd("omarchy-launch-shell")
  hl.exec_cmd("omarchy-powerprofiles-init")
  -- Watches for monitors being plugged in and the lid closing.
  hl.exec_cmd(app("omarchy-hyprland-monitor-watch"))
  -- Mounts USB drives as they're plugged in.
  hl.exec_cmd(app("udiskie --automount --no-notify --no-tray"))
  -- herdr's server starts inside the session so its panes can reach the clipboard.
  hl.exec_cmd(app("herdr server"))
  -- Night light (profiles in hyprsunset.conf).
  hl.exec_cmd(app("hyprsunset"))
end)
