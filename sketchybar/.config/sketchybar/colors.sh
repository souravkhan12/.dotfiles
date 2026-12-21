#!/bin/bash
# Loads the active palette (dark | light). Switch with: ~/.config/sketchybar/theme.sh toggle
_RICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export RICE_THEME="$(cat "$HOME/.local/state/rice/theme" 2>/dev/null || echo dark)"
[ -f "$_RICE_DIR/themes/$RICE_THEME.sh" ] || RICE_THEME=dark
source "$_RICE_DIR/themes/$RICE_THEME.sh"
export TRANSPARENT=0x00000000
