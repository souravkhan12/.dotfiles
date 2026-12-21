#!/bin/bash
# theme.sh [dark|light|toggle] — switch macOS appearance, iTerm (follows appearance),
# wallpaper, window borders and sketchybar together.
STATE="$HOME/.local/state/rice"; mkdir -p "$STATE"
CUR="$(cat "$STATE/theme" 2>/dev/null || echo dark)"
case "${1:-toggle}" in
  dark|light) NEW="$1" ;;
  toggle)     [ "$CUR" = dark ] && NEW=light || NEW=dark ;;
  *) echo "usage: $0 [dark|light|toggle]" >&2; exit 1 ;;
esac
echo "$NEW" > "$STATE/theme"
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/colors.sh"

DARK=false; [ "$NEW" = dark ] && DARK=true
osascript -e "tell application \"System Events\" to tell appearance preferences to set dark mode to $DARK"
osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$WALLPAPER\""
/opt/homebrew/bin/borders active_color="$BORDER_ACTIVE" inactive_color=0x00000000 >/dev/null 2>&1 &
/opt/homebrew/bin/sketchybar --reload
