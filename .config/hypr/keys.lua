-- Keybindings. None of Omarchy's defaults load; everything bound is listed here.
-- https://wiki.hypr.land/Configuring/Basics/Binds/

local mod = "SUPER"
local function key(keys, dispatcher, opts)
  if type(dispatcher) == "string" then
    dispatcher = hl.dsp.exec_cmd(dispatcher)
  end
  hl.bind(keys, dispatcher, opts)
end
-- Omarchy's shell listens for these global shortcuts, so a press spawns nothing.
local function shell(name)
  return hl.dsp.global("omarchy:" .. name)
end
local locked = { locked = true }
local locked_repeat = { locked = true, repeating = true }

-- Windows --------------------------------------------------------------------

key(mod .. " + Q", hl.dsp.window.close())
key(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
key(mod .. " + T", hl.dsp.window.float({ action = "toggle" }))
key(mod .. " + O", "omarchy-hyprland-window-pop") -- float and pin on top

key(mod .. " + H", hl.dsp.focus({ direction = "l" }))
key(mod .. " + L", hl.dsp.focus({ direction = "r" }))
key(mod .. " + J", hl.dsp.focus({ direction = "d" }))
key(mod .. " + K", hl.dsp.focus({ direction = "u" }))
key(mod .. " + SHIFT + H", hl.dsp.window.swap({ direction = "l" }))
key(mod .. " + SHIFT + L", hl.dsp.window.swap({ direction = "r" }))

-- Workspaces animate as a vertical stack, so swapping past the top or bottom
-- edge sends the window to the previous or next workspace on this monitor.
-- Pinning holds the window still on screen while the workspaces slide past it.
-- Only floating windows can pin, so a tiled one floats in place and tiles again
-- once the slide is over. The timeout matches the workspaces animation (speed 4).
local function carry_to_workspace(win, target)
  local sel = "address:" .. win.address
  local tiled = not win.floating
  if tiled then
    local x, y, w, h = win.at.x, win.at.y, win.size.x, win.size.y
    hl.dispatch(hl.dsp.window.float({ action = "on", window = sel }))
    hl.dispatch(hl.dsp.window.resize({ x = w, y = h, window = sel }))
    hl.dispatch(hl.dsp.window.move({ x = x, y = y, window = sel }))
  end
  hl.dispatch(hl.dsp.window.pin({ action = "on", window = sel }))
  hl.dispatch(hl.dsp.focus({ workspace = tostring(target) }))
  hl.timer(function()
    hl.dispatch(hl.dsp.window.pin({ action = "off", window = sel }))
    if tiled then
      hl.dispatch(hl.dsp.window.float({ action = "off", window = sel }))
    end
  end, { timeout = 450, type = "oneshot" })
end

local function swap_or_push(direction)
  return function()
    local win = hl.get_active_window()
    local ws = win and win.workspace
    if not win or not ws then
      return
    end

    -- A floating window has no neighbours to swap with, so it always pushes.
    local top, bottom = win.at.y, win.at.y + win.size.y
    local left, right = win.at.x, win.at.x + win.size.x
    for _, other in ipairs(win.floating and {} or hl.get_workspace_windows(tostring(ws.id))) do
      if other.address ~= win.address and not other.floating and not other.hidden then
        local overlaps = other.at.x < right and other.at.x + other.size.x > left
        local beyond = direction == "u" and other.at.y + other.size.y <= top
          or direction == "d" and other.at.y >= bottom
        if overlaps and beyond then
          hl.dispatch(hl.dsp.window.swap({ direction = direction }))
          return
        end
      end
    end

    -- Each monitor owns a block of ten workspaces (11-20 on the second), so stay in this block.
    local target = ws.id + (direction == "u" and -1 or 1)
    if math.floor(target / 10) == math.floor(ws.id / 10) and target % 10 >= 1 then
      carry_to_workspace(win, target)
    end
  end
end

key(mod .. " + SHIFT + J", swap_or_push("d"))
key(mod .. " + SHIFT + K", swap_or_push("u"))

key("ALT + TAB", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.bring_to_top())
end)

key(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
key(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- A popped-out window (SUPER+O) moved to another monitor is re-centred there,
-- because Hyprland keeps its old offset, which can land it off a smaller screen.
hl.on("window.move_to_workspace", function(window, workspace)
  if not (window and workspace and window.monitor and workspace.monitor) then
    return
  end
  if window.monitor.id == workspace.monitor.id then
    return
  end
  for _, tag in ipairs(window.tags or {}) do
    if tag == "pop" then
      local target = "address:" .. window.address
      hl.timer(function()
        hl.dispatch(hl.dsp.window.center({ window = target }))
      end, { timeout = 1, type = "oneshot" })
      return
    end
  end
end)

-- Workspaces -------------------------------------------------------------------

-- 1-0 go to (or send a window to) this monitor's workspaces 1-10. Key codes
-- 10-19 are the number row on any layout. o.workspaces comes from Omarchy's
-- per-monitor workspace module, loaded in hyprland.lua.
for n = 1, 10 do
  local num = "code:" .. tostring(n + 9)
  key(mod .. " + " .. num, o.workspaces.focus(n))
  key(mod .. " + SHIFT + " .. num, o.workspaces.move_window(n))
end

key(mod .. " + W", "workspace-layout-cycle")
key(mod .. " + grave", hl.dsp.workspace.toggle_special("scratchpad"))
key(mod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

-- Apps -------------------------------------------------------------------------

-- Opens in the focused terminal's folder.
key(mod .. " + RETURN", function()
  local win = hl.get_active_window()
  hl.exec_cmd("omarchy-launch-terminal" .. ((win and win.pid) and (" --pid=" .. win.pid) or ""))
end)
key(mod .. " + E", "omarchy-launch-nautilus")
key(mod .. " + N", "ghostty -e zsh -lic tj")
key(mod .. " + SHIFT + D", "brain-dump")
key(mod .. " + SHIFT + T", "omarchy-launch-or-focus org.marian.tasks " .. os.getenv("HOME") .. "/.local/bin/tasks-open")
key(mod .. " + SHIFT + Y", "clipyt")

local calculator = "ghostty --class=org.omarchy.bc --title=calc --font-size=18 -e bc-calc"
key(mod .. " + CTRL + Q", calculator)
key("XF86Calculator", calculator)

local loupe = "hyprloupe -a -n -d -s 3.2 -u 500 -D 0.5"
key(mod .. " + Z", loupe)
key(mod .. " + mouse:274", loupe)

-- Omarchy shell ------------------------------------------------------------------

key(mod .. " + SPACE", shell("menu.root"))
key(mod .. " + ALT + SPACE", "omarchy-shell omarchy.dock apps")
key(mod .. " + ESCAPE", shell("menu.system"))
key("XF86PowerOff", shell("menu.system"), locked)

key(mod .. " + comma", shell("ipc.notifications.act")) -- dismiss, open or focus the last one
key(mod .. " + SHIFT + comma", shell("ipc.notifications.dismissAll"))
key(mod .. " + CTRL + comma", "omarchy-shell notifications keyboard")
key(mod .. " + ALT + comma", shell("ipc.notifications.dismissOne"))
key(mod .. " + SHIFT + ALT + comma", shell("ipc.notifications.showHistory"))

key(mod .. " + SHIFT + S", "omarchy-capture-screenshot")
key("PRINT", "omarchy-capture-screenshot")

-- Dictation while F9 is held. The release half ignores modifiers and doesn't
-- swallow the key, so typing during the hold still stops it.
key("F9", "omarchy-dictation start")
key("F9", "omarchy-dictation stop", { release = true, transparent = true, ignore_mods = true, non_consuming = true })

-- Volume, brightness and media (with Omarchy's on-screen popup) ------------------

key("XF86AudioRaiseVolume", shell("audio.raise"), locked_repeat)
key("XF86AudioLowerVolume", shell("audio.lower"), locked_repeat)
key("XF86AudioMute", shell("audio.mute-toggle"), locked)
key("XF86AudioMicMute", "omarchy-audio-input-mute", locked)
key("ALT + XF86AudioRaiseVolume", "omarchy-audio-output-volume +1", locked_repeat)
key("ALT + XF86AudioLowerVolume", "omarchy-audio-output-volume -1", locked_repeat)
key("SHIFT + XF86AudioMute", "audio-output", locked)

key("XF86MonBrightnessUp", shell("brightness.raise"), locked_repeat)
key("XF86MonBrightnessDown", shell("brightness.lower"), locked_repeat)
key("SHIFT + XF86MonBrightnessUp", "omarchy-brightness-display 100%", locked_repeat)
key("SHIFT + XF86MonBrightnessDown", "omarchy-brightness-display 1%", locked_repeat)
key("ALT + XF86MonBrightnessUp", "omarchy-brightness-display +1%", locked_repeat)
key("ALT + XF86MonBrightnessDown", "omarchy-brightness-display 1%-", locked_repeat)
key("XF86KbdBrightnessUp", "omarchy-brightness-keyboard up", locked_repeat)
key("XF86KbdBrightnessDown", "omarchy-brightness-keyboard down", locked_repeat)
key("XF86KbdLightOnOff", "omarchy-brightness-keyboard cycle", locked)

key("XF86AudioPlay", shell("ipc.media.playPause"), locked)
key("XF86AudioPause", shell("ipc.media.playPause"), locked)
key("XF86AudioNext", shell("ipc.media.next"), locked)
key("XF86AudioPrev", shell("ipc.media.previous"), locked)
key("SHIFT + XF86AudioPlay", "omarchy-audio-source-switch", locked)
key("SHIFT + XF86AudioPause", "omarchy-audio-source-switch", locked)
key("XF86Eject", "eject", locked)

-- Hyprland ---------------------------------------------------------------------

key(mod .. " + SHIFT + R", "hyprctl reload")
