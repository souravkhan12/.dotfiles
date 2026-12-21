#!/bin/bash
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
if [ "$SENDER" = "mouse.clicked" ]; then open -a "Activity Monitor"; exit 0; fi
FREE=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%","",$2); print $2}')
sketchybar --set "$NAME" label="$((100 - ${FREE:-0}))%"
