#!/bin/bash
# hover <normal-bg> <hover-bg> : animate background on mouse enter/exit, then exit.
hover() {
  case "$SENDER" in
    mouse.entered) sketchybar --animate tanh 10 --set "$NAME" background.color="$2"; exit 0 ;;
    mouse.exited)  sketchybar --animate tanh 10 --set "$NAME" background.color="$1"; exit 0 ;;
  esac
}
