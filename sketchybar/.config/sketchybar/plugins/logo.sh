#!/bin/bash
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$PILL_BG" "$HL_MED"
case "$SENDER" in
  mouse.clicked)        sketchybar --set "$NAME" popup.drawing=toggle ;;
  mouse.exited.global)  sketchybar --set "$NAME" popup.drawing=off ;;
esac
