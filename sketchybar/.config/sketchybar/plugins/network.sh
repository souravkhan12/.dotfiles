#!/bin/bash
source "$CONFIG_DIR/icons.sh"
IF=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')
if [ -z "$IF" ]; then
  sketchybar --set "$NAME" icon="$ICON_NET_OFF" label="offline"; exit 0
fi
SSID=$(ipconfig getsummary "$IF" 2>/dev/null | awk -F' SSID : ' '/ SSID : / {print $2}')
case "$SSID" in
  "")           sketchybar --set "$NAME" icon="$ICON_ETHERNET" label="$IF" ;;
  "<redacted>") sketchybar --set "$NAME" icon="$ICON_WIFI" label="wi-fi" ;;
  *)            sketchybar --set "$NAME" icon="$ICON_WIFI" label="$SSID" ;;
esac
