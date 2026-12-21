#!/bin/bash
# click: menu with IP (click to copy) + Wi-Fi / Network settings
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/icons.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
IF=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')
IP=$( [ -n "$IF" ] && ipconfig getifaddr "$IF")

case "$SENDER" in
  mouse.clicked)
    sketchybar --set network.ip label="${IP:-no address}" \
               --set "$NAME" popup.drawing=toggle
    exit 0 ;;
  mouse.exited.global) sketchybar --set "$NAME" popup.drawing=off; exit 0 ;;
esac

if [ -z "$IF" ]; then
  sketchybar --set "$NAME" icon="$ICON_NET_OFF" icon.color=$LOVE label="offline"; exit 0
fi
SSID=$(ipconfig getsummary "$IF" 2>/dev/null | awk -F' SSID : ' '/ SSID : / {print $2}')
case "$SSID" in
  "")           sketchybar --set "$NAME" icon="$ICON_ETHERNET" icon.color=$PINE label="$IF" ;;
  "<redacted>") sketchybar --set "$NAME" icon="$ICON_WIFI" icon.color=$PINE label="wi-fi" ;;
  *)            sketchybar --set "$NAME" icon="$ICON_WIFI" icon.color=$PINE label="$SSID" ;;
esac
