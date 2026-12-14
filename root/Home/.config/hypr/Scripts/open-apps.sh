#!/bin/sh
# open an app only if it has no window yet
open() {
    name=$1; shift
    hyprctl clients -j | jq -e --arg n "$name" 'any(.[]; .class | test($n; "i"))' >/dev/null && return
    setsid -f "$@" >/dev/null 2>&1
}

NAME="aerethium"
TIMEOUT=30   # seconds to wait for each app

# launch through Hyprland so the window lands on the current workspace
hl_exec() {
    out=$(hyprctl dispatch "hl.dsp.exec_cmd(\"$1\")" 2>&1)
    [ "$out" = "ok" ] || hyprctl dispatch exec "$1" >/dev/null 2>&1
}

# is there a window whose class matches <regex>?
has() {
    hyprctl clients -j | jq -e --arg n "$1" 'any(.[]; .class | test($n; "i"))' >/dev/null
}

# switch workspace (Lua config syntax, legacy fallback)
goto_ws() {
    out=$(hyprctl dispatch "hl.dsp.focus({ workspace = $1 })" 2>&1)
    [ "$out" = "ok" ] || hyprctl dispatch workspace "$1" >/dev/null 2>&1
}

# wait until a window of <regex> shows up, or give up after TIMEOUT
wait_for() {
    i=0
    while ! has "$1"; do
        i=$((i + 1))
        [ "$i" -ge $((TIMEOUT * 4)) ] && return 1
        sleep 0.25
    done
}

# open an app on a specific workspace and wait for its window
addr_of() { hyprctl clients -j | jq -r --arg n "$1" 'first(.[] | select(.class | test($n; "i"))) | .address'; }
ws_of()   { hyprctl clients -j | jq -r --arg a "$1" '.[] | select(.address == $a) | .workspace.id'; }
cur_ws()  { hyprctl activeworkspace -j | jq -r '.id'; }

# move a window to a workspace without following it
move_silent() {
    hyprctl dispatch "hl.dsp.window.move({ workspace = $1, window = \"address:$2\", follow = false })" >/dev/null 2>&1
    sleep 0.1
    [ "$(ws_of "$2")" = "$1" ] || hyprctl dispatch movetoworkspacesilent "$1,address:$2" >/dev/null 2>&1
}

# open an app, then send its window to <ws> while you stay where you are
open_on() {
    ws=$1; cls=$2; shift 2
    has "$cls" && return 0
    here=$(cur_ws)
    hl_exec "$*"
    wait_for "$cls" || return 1
    move_silent "$ws" "$(addr_of "$cls")"
    [ "$(cur_ws)" = "$here" ] || goto_ws "$here"
}

open tauon tauon

if command -v vesktop >/dev/null; then
    open vesktop vesktop
else
    open vesktop flatpak run dev.vencord.Vesktop
fi

wa=$(pacman -Qlq whatsapp-linux-desktop-bin | grep '\.desktop$' | head -n1)
open whatsapp gtk-launch "$(basename "$wa")"

# --- workspace apps, one after the other ---
open_on 1 zen      zen-browser
open_on 94 obsidian obsidian

# --- check everything ---
missing=""
for app in zen obsidian tauon vesktop whatsapp; do
    wait_for "$app" || missing="$missing $app"
done


if [ -z "$missing" ]; then
    notify-send -a "Session" -i emblem-ok-symbolic \
        "All set, $NAME" "Everything is set up and your apps are open."
else
    notify-send -a "Session" -u critical -i dialog-warning \
        "Not quite, $NAME" "These didn't open:$missing"
fi
