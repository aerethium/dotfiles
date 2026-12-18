#!/bin/sh
export PATH="$HOME/bar-fork/ryoku/shell/scripts:$PATH" QML2_IMPORT_PATH="$HOME/.local/lib/qt6/qml" RYOSHOT_ACTION=shot
ready="${XDG_RUNTIME_DIR:-/tmp}/ryoku/ryoshot-warm-ready"
rm -f "$ready"
prev=""
if p=$(ryoku wm act cursor.visibility hidden 2>/dev/null); then
    case $p in hidden|visible) prev=$p; sleep 0.08 ;; esac
fi
restore() { [ -n "$prev" ] && ryoku wm act cursor.visibility "$prev" >/dev/null 2>&1; }
restore
exec ryoku-cmd-ryoshot
