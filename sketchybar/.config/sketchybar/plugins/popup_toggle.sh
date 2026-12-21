#!/bin/bash
# generic: hover highlight, click toggles this item's popup, click elsewhere closes it
source "$CONFIG_DIR/colors.sh"; source "$CONFIG_DIR/helpers/hover.sh"
hover "$TRANSPARENT" "$HL_MED"
case "$SENDER" in
  mouse.clicked)       sketchybar --set "$NAME" popup.drawing=toggle ;;
  mouse.exited.global) sketchybar --set "$NAME" popup.drawing=off ;;
esac
