#!/bin/bash
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/icons.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
if [ "$SENDER" = "mouse.clicked" ]; then
  # detach: theme.sh reloads sketchybar, which would kill this script
  nohup "$CONFIG_DIR/theme.sh" toggle >/dev/null 2>&1 &
  exit 0
fi
if [ "$RICE_THEME" = dark ]; then
  sketchybar --set "$NAME" icon="$ICON_MOON" icon.color=$IRIS
else
  sketchybar --set "$NAME" icon="$ICON_SUN" icon.color=$GOLD
fi
