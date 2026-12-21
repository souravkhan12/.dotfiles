#!/bin/bash
FREE=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%","",$2); print $2}')
sketchybar --set "$NAME" label="$((100 - ${FREE:-0}))%"
