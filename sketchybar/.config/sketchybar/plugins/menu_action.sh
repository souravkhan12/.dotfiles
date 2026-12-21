#!/bin/bash
# menu_action.sh <parent-item> <action> : close the popup, then run the action
sketchybar --set "$1" popup.drawing=off
S="x-apple.systempreferences:"
case "$2" in
  about)    open "${S}com.apple.SystemProfiler.AboutExtension" ;;
  settings) open -a "System Settings" ;;
  activity) open -a "Activity Monitor" ;;
  lock)     pmset displaysleepnow ;;
  sleep)    pmset sleepnow ;;
  restart)  osascript -e 'tell app "loginwindow" to «event aevtrrst»' ;;   # macOS asks to confirm
  shutdown) osascript -e 'tell app "loginwindow" to «event aevtrsdn»' ;;   # macOS asks to confirm
  copy-ip)  IF=$(route -n get default | awk '/interface:/ {print $2}')
            ipconfig getifaddr "$IF" | tr -d '\n' | pbcopy
            osascript -e 'display notification "IP address copied" with title "Network"' ;;
  wifi)     open "${S}com.apple.wifi-settings-extension" ;;
  network)  open "${S}com.apple.Network-Settings.extension" ;;
esac
