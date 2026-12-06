
local M = {}

--- Workspaces animate as a vertical stack, so swapping past the top or bottom
--- edge sends the window to the previous or next workspace on this monitor.
--- Pinning holds the window still on screen while the workspaces slide past it.
--- Only floating windows can pin, so a tiled one floats in place and tiles again
--- once the slide is over. The timeout matches the workspaces animation (speed 4).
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

function M.swap_or_push(direction)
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

return M

