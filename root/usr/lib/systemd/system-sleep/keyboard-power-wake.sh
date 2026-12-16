#!/bin/sh
[ "$1" = pre ] || exit 0
find /sys/devices -path '*/power/wakeup' | while read -r f; do
    case "$f" in
        */serio0/*) echo enabled > "$f" ;;              # laptop keyboard
        */PNP0C0C:*|*/LNXPWRBN:*) echo enabled > "$f" ;; # power button
        */PNP0C09:??/power/wakeup) ;;                    # embedded controller, leave as is
        *) echo disabled > "$f" 2>/dev/null ;;
    esac
done
