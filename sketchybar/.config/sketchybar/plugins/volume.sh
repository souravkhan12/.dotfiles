#!/bin/bash
# left-click: mute · scroll: volume · right-click: Sound settings
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/icons.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
SOUND_SETTINGS="x-apple.systempreferences:com.apple.Sound-Settings.extension"
CUR=$(osascript -e 'output volume of (get volume settings)')

case "$SENDER" in
  mouse.clicked)
    if [ "$BUTTON" = "right" ] || [ "$CUR" = "missing value" ]; then open "$SOUND_SETTINGS"
    else osascript -e 'set volume output muted not (output muted of (get volume settings))'; fi
    SENDER=forced ;;
  mouse.scrolled)
    [ "$CUR" = "missing value" ] && exit 0
    NEW=$(( CUR + ${SCROLL_DELTA:-0} * 2 )); [ $NEW -lt 0 ] && NEW=0; [ $NEW -gt 100 ] && NEW=100
    osascript -e "set volume output volume $NEW"; exit 0 ;;
esac

if [ "$CUR" = "missing value" ]; then
  # HDMI/DisplayPort audio: macOS can't set its level — show the device instead
  DEV=$(system_profiler SPAudioDataType 2>/dev/null | awk '/^        [^ ].*:$/ {n=$0} /Default Output Device: Yes/ {gsub(/^ +|:$/,"",n); print n; exit}')
  sketchybar --set "$NAME" icon="$ICON_SPEAKER" icon.color=$MUTED label="${DEV%% *}"
  exit 0
fi
MUTED=$(osascript -e 'output muted of (get volume settings)')
VOL=${INFO:-$CUR}
if [ "$MUTED" = "true" ] || [ "$VOL" = "0" ]; then ICON=$ICON_VOL_MUTE
elif [ "$VOL" -ge 60 ]; then ICON=$ICON_VOL_HIGH
elif [ "$VOL" -ge 25 ]; then ICON=$ICON_VOL_MED
else ICON=$ICON_VOL_LOW; fi
sketchybar --set "$NAME" icon="$ICON" icon.color=$FOAM label="${VOL}%"
