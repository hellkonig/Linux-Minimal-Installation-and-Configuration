#!/bin/bash
# Lid handler - checks lid state on startup and monitors for changes

LAPTOP_SCREEN="eDP-1"
LID_STATE="/proc/acpi/button/lid/LID0/state"

has_external() {
    local outputs
    outputs=$(swaymsg -t get_outputs -r 2>/dev/null) || return 2
    printf '%s\n' "$outputs" | python3 -c '
import json
import sys

try:
    outputs = json.load(sys.stdin)
    has_external = any(
        output.get("active") and output.get("name") != sys.argv[1]
        for output in outputs
    )
except (AttributeError, TypeError, ValueError):
    sys.exit(2)

sys.exit(0 if has_external else 1)
' "$LAPTOP_SCREEN"
}

lid_state() {
    grep -oP 'state:\s*\K\w+' "$LID_STATE" 2>/dev/null || echo open
}

handle_close() {
    if has_external; then
        swaymsg output "$LAPTOP_SCREEN" disable
    else
        case $? in
            1) systemctl suspend ;;
            *) echo 'Unable to check Sway outputs; keeping the laptop awake' >&2 ;;
        esac
    fi
}

handle_open() {
    swaymsg output "$LAPTOP_SCREEN" enable 2>/dev/null
}

# Wait for sway
sleep 1

# Initial check
state=$(lid_state)
if [ "$state" = closed ]; then
    handle_close
else
    handle_open
fi

# Monitor loop
prev="$state"
while :; do
    curr=$(lid_state)
    if [ "$curr" != "$prev" ]; then
        if [ "$curr" = closed ]; then
            handle_close
        else
            handle_open
        fi
        prev="$curr"
    fi
    sleep 0.5
done
