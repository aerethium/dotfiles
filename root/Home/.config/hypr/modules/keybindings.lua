local defaults = require("modules.defaults")
local mainMod = "SUPER"

-- wallpaper selected
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("skwd-wall-v2"))

-- notifications menue
hl.bind("SUPER + N", hl.dsp.exec_cmd("swaync-client -t"))

-- terminal
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(defaults.terminal))

-- vicinae
-- hl.bind("ALT + space", hl.dsp.exec_cmd("vicinae toggle"))

-- close window
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- nautilus
hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd("nautilus --new-window"))

-- floating window toggle
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))

-- split screen toggle
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- pin window
hl.bind("SUPER + P", hl.dsp.window.pin())

-- zen-browser
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("zen-browser"))

-- obsidian
hl.bind("SUPER + SHIFT + O", hl.dsp.exec_cmd("obsidian"))

-- tauon music player
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("tauon"))

-- kill all active windows of the selected app
hl.bind(
    "SUPER + SHIFT + Q",
    hl.dsp.exec_cmd([[bash -c 'pkill -9 -i $(hyprctl activewindow -j | jq -r ".class" | awk -F. "{print \$NF}")']]),
    { description = "Kill all instances" }
)

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Workspaces: SUPER + 1/2/3 = workspaces 1/2/3 | SUPER + A/S/D = workspaces 4/5/6
-- (SHIFT + key moves the focused window there)
-- leaving z/x/c slides top to bottom
local function slide(style)
    hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "bouncy", style = style })
end
local function go(ws)
    local cur = hl.get_active_workspace()
    local named = cur and (tonumber(cur.name) or 0) >= 97
    if named then slide("slidevert top") end
    hl.dispatch(hl.dsp.focus({ workspace = ws }))
    if named then slide("slide") end
end

local ws_keys = { ["1"] = 1, ["2"] = 2, ["3"] = 3, A = 94, S = 95, D = 96, ["7"] = 7, ["8"] = 8, ["9"] = 9 }
for key, ws in pairs(ws_keys) do
    hl.bind(mainMod .. " + " .. key, function() go(ws) end)
    if key ~= "S" then hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws })) end
end

-- Named workspaces z / x / c (slide bottom to top)
for key, ws in pairs({ Z = 97, X = 98, C = 99 }) do
    hl.workspace_rule({ workspace = tostring(ws), animation = "slidevert bottom" })
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- SUPER + 0: open a new workspace right after the highest one that exists
hl.bind(mainMod .. " + 0", function()
    local ok = pcall(function()
        local max = 0
        for _, w in ipairs(hl.get_workspaces()) do
            if w.id and w.id < 94 and w.id > max then max = w.id end
        end
        hl.dispatch(hl.dsp.focus({ workspace = max + 1 }))
    end)
    if not ok then
        hl.dispatch(hl.dsp.focus({ workspace = "empty" }))
    end
end)

-- Scroll through workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB drag
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume / mic / brightness (locked = works even on the lock screen, repeating = holdable)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),       { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),      { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("sh -c 'qs -c MacShell ipc call hardware brightnessUp >/dev/null 2>&1 || brightnessctl -e4 -n2 set 2%+'"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("sh -c 'qs -c MacShell ipc call hardware brightnessDown >/dev/null 2>&1 || brightnessctl -e4 -n2 set 2%-'"), { locked = true, repeating = true })

-- Media keys (requires playerctl)
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),        { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),    { locked = true })

-- Screenshot all
hl.bind(
    "SUPER + CTRL + A",
    hl.dsp.exec_cmd([[grim /tmp/screenshot.png && wl-copy < /tmp/screenshot.png && cp /tmp/screenshot.png ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png]])
)


-- Toggle: disable all transparency + blur (SUPER + B)
local flat_mode = false
hl.bind(mainMod .. " + B", function()
    flat_mode = not flat_mode
    if flat_mode then
        hl.config({
            decoration = {
                active_opacity   = 1.0,
                inactive_opacity = 1.0,
                blur = { enabled = false },
            },
        })
        hl.exec_cmd("notify-send -t 1500 'Transparency + blur' 'OFF'")
    else
        hl.config({
            decoration = {
                active_opacity   = 0.95,
                inactive_opacity = 0.75,
                blur = { enabled = true },
            },
        })
        hl.exec_cmd("notify-send -t 1500 'Transparency + blur' 'ON'")
    end
end)
-- reloading-forked-top-bar
hl.bind("SUPER + CTRL + B", hl.dsp.exec_cmd([[sh -c 'pkill -x ryoku-shell; pkill -f "[q]s -c shell"; sleep 0.7; XDG_SESSION_ID=none RYOKU_SHELL_DIR=$HOME/bar-fork/ryoku/shell PATH=$HOME/bar-fork/ryoku/shell/scripts:$PATH setsid -f $HOME/bar-fork/ryoku/shell/ipc/ryoku-shell daemon']]))
-- Snappy Switcher: ALT + TAB / ALT + SHIFT + TAB (MRU window switcher)
hl.bind("ALT + Tab", hl.dsp.exec_cmd("snappy-switcher next --mod alt"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("snappy-switcher prev --mod alt"))

-- Night light: SUPER + L toggle | SUPER + = warmer | SUPER + - cooler
local night_light = false
local night_temp  = 4000

local function apply_night(msg)
    local arg = night_light and ("temperature " .. night_temp) or "identity"
    hl.exec_cmd("sh -c 'hyprctl hyprsunset " .. arg .. " >/dev/null 2>&1 || { pkill -x hyprsunset; setsid -f hyprsunset; sleep 1; hyprctl hyprsunset " .. arg .. "; }'")
    hl.exec_cmd("notify-send -t 1500 'Night light' '" .. msg .. "'")
end

hl.bind(mainMod .. " + L", function()
    night_light = not night_light
    apply_night(night_light and ("ON " .. night_temp .. "K") or "OFF")
end)

hl.bind(mainMod .. " + equal", function()
    night_light = true
    night_temp = math.max(1500, night_temp - 250)
    apply_night(night_temp .. "K")
end, { repeating = true })

hl.bind(mainMod .. " + minus", function()
    night_light = true
    night_temp = math.min(6000, night_temp + 250)
    apply_night(night_temp .. "K")
end, { repeating = true })


-- hymission settings (optional, delete if you want the defaults)
hl.config({
  plugin = {
    hymission = {
      toggle_switch_mode = 1,
      switch_toggle_auto_next = 1,
      switch_release_key = "Super_L",
    },
  },
})



if hl.plugin and hl.plugin.hymission then
  hl.bind("SUPER + TAB", hl.plugin.hymission.toggle)
  hl.bind("SUPER + SHIFT + TAB", function()
    hl.plugin.hymission.toggle("reverse")
  end)
end


hl.bind("SUPER + R", hl.dsp.layout("colresize +conf"))



hl.bind("SUPER + w", function()
    hl.plugin.scrolloverview.overview("toggle all")
end)


-- MacShell
local qs = "qs -c MacShell ipc call "
hl.bind("ALT + space",       hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind("SUPER + V",         hl.dsp.exec_cmd(qs .. "spotlight clipboard"))
hl.bind("SUPER + period",    hl.dsp.exec_cmd(qs .. "spotlight emoji"))
hl.bind("SUPER + comma",     hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd("sh ~/.config/quickshell/MacLock/lock-via-ipc.sh"))

hl.bind("SUPER + Escape", hl.dsp.exec_cmd(qs .. "spotlight actions"))

-- PrtSc key (sends SUPER + SHIFT + S)
-- hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd([[grim /tmp/screenshot.png && wl-copy < /tmp/screenshot.png && cp /tmp/screenshot.png ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png]]))
hl.bind("SUPER + CTRL + S", hl.dsp.exec_cmd([[sh -c 'env PATH=$HOME/bar-fork/ryoku/shell/ipc:$HOME/bar-fork/ryoku/shell/scripts:$PATH QML2_IMPORT_PATH=$HOME/.local/lib/qt6/qml RYOSHOT_ACTION=shot ryoku-cmd-ryoshot >>/tmp/ryoshot-bind.log 2>&1']]))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd([[sh -c 'env PATH=$HOME/bar-fork/ryoku/shell/ipc:$HOME/bar-fork/ryoku/shell/scripts:$PATH QML2_IMPORT_PATH=$HOME/.local/lib/qt6/qml RYOSHOT_ACTION=shot ryoku-cmd-ryoshot >>/tmp/ryoshot-bind.log 2>&1']]))

-- Star key (XF86Favorites) acts as Insert
hl.bind("XF86Favorites", hl.dsp.send_shortcut({ mods = "", key = "Insert", window = "activewindow" }))

hl.bind("SUPER + SHIFT + space", hl.dsp.exec_cmd("sh ~/.config/hypr/Scripts/open-apps.sh"))
