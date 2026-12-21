#!/bin/bash
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$ROSE" "$GOLD"
if [ "$SENDER" = "mouse.clicked" ]; then open -a Calendar; exit 0; fi
sketchybar --set "$NAME" label="$(date '+%-I:%M')"
