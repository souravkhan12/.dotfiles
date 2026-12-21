#!/bin/bash
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
if [ "$SENDER" = "mouse.clicked" ]; then open -a "Activity Monitor"; exit 0; fi
CORES=$(sysctl -n hw.logicalcpu)
LOAD=$(ps -A -o %cpu= | awk -v c="$CORES" '{s+=$1} END {printf "%d", s/c}')
COLOR=$LOVE; [ "$LOAD" -ge 70 ] && COLOR=$GOLD
sketchybar --set "$NAME" label="${LOAD}%" icon.color=$COLOR
