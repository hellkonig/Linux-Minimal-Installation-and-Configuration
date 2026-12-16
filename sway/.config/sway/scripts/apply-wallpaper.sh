#!/bin/bash
# Load the local wallpaper on all displays without tracking images in Git.

WALLPAPER="$HOME/Pictures/wallpapers/current"
BACKGROUND_COLOR="#21252D"

if [[ -f "$WALLPAPER" && -r "$WALLPAPER" ]]; then
    exec swaymsg "output * bg \"$WALLPAPER\" fill $BACKGROUND_COLOR"
else
    exec swaymsg "output * bg $BACKGROUND_COLOR solid_color"
fi
