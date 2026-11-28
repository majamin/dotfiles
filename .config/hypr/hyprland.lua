-- Hyprland config. Omarchy stays installed for the bar, menus and lock screen,
-- but none of its Hyprland defaults load here. The Omarchy modules this config
-- still uses are loaded by name, and the reason is next to each one.

-- Omarchy's bootstrap puts ~/.config, ~/.local/state and $OMARCHY_PATH on the
-- Lua path, so require("hypr.keys") reads ~/.config/hypr/keys.lua.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Omarchy: per-monitor workspaces (1-10 on each monitor). The bar reads the
-- same state to label workspaces. It is built on Omarchy's helper library,
-- which has to load first. keys.lua uses o.workspaces from it.
require("default.hypr.helpers")
require("default.hypr.monitor-workspaces")

require("hypr.env")
require("hypr.look")
require("hypr.devices")
require("hypr.displays")
require("hypr.windows")
require("hypr.keys")
require("hypr.startup")

-- Omarchy: toggle state. This turns the laptop panel off when the lid closes,
-- restores saved workspace layouts (SUPER+W) and drives the Toggle section of
-- the Omarchy menu.
require("default.hypr.toggles")
