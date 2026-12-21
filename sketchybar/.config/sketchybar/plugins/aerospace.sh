#!/bin/bash
# Redraws every workspace pill: number + icons of the apps living there.
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/helpers/icon_map.sh"

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
WINDOWS="$(aerospace list-windows --all --format '%{workspace}|%{app-name}')"
PERSISTENT=" 1 2 3 4 5 6 "

args=()
for sid in $(seq 1 9); do
  icons=""
  while IFS= read -r app; do
    [ -z "$app" ] && continue
    __icon_map "$app"
    icons+="$icon_result "
  done <<< "$(printf '%s\n' "$WINDOWS" | awk -F'|' -v s="$sid" '$1==s {print $2}' | sort -u)"
  icons="${icons% }"

  draw=on
  if [ -z "$icons" ] && [ "$sid" != "$FOCUSED" ] && [[ "$PERSISTENT" != *" $sid "* ]]; then
    draw=off
  fi

  label_draw=on; [ -z "$icons" ] && label_draw=off

  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set space.$sid drawing=$draw background.color=$IRIS \
           icon.color=$BASE label.color=$BASE label="$icons" label.drawing=$label_draw \
           icon.padding_right=$([ $label_draw = on ] && echo 4 || echo 10))
  else
    color=$SUBTLE; [ -n "$icons" ] && color=$TEXT
    args+=(--set space.$sid drawing=$draw background.color=$TRANSPARENT \
           icon.color=$color label.color=$SUBTLE label="$icons" label.drawing=$label_draw \
           icon.padding_right=$([ $label_draw = on ] && echo 4 || echo 10))
  fi
done

sketchybar --animate tanh 12 "${args[@]}"
