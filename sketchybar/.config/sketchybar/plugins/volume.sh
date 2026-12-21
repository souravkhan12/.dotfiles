#!/bin/bash
source "$CONFIG_DIR/icons.sh"
VOL="${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
MUTED=$(osascript -e 'output muted of (get volume settings)')
if [ "$MUTED" = "true" ] || [ "$VOL" = "0" ] || [ "$VOL" = "missing value" ]; then ICON=$ICON_VOL_MUTE; VOL=0
elif [ "$VOL" -ge 60 ]; then ICON=$ICON_VOL_HIGH
elif [ "$VOL" -ge 25 ]; then ICON=$ICON_VOL_MED
else ICON=$ICON_VOL_LOW; fi
sketchybar --set "$NAME" icon="$ICON" label="${VOL}%"
