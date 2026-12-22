#!/bin/bash
# Restart AeroSpace and put windows back in their workspaces.
# Called by items/aerospace_display.lua. Does nothing if AeroSpace is disabled.
PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin
pid=$(pgrep -x AeroSpace) || exit 0
windows=$(aerospace list-windows --all --format '%{window-id} %{workspace} %{window-layout}') || exit 0
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)
workspace=$(aerospace list-workspaces --focused)
osascript -e 'tell application id "bobko.aerospace" to quit' >/dev/null 2>&1
for _ in {1..50}; do kill -0 "$pid" 2>/dev/null || break; sleep 0.1; done
kill -0 "$pid" 2>/dev/null && { echo "AeroSpace did not quit" >&2; exit 1; }
open -a AeroSpace
for _ in {1..50}; do aerospace list-workspaces --focused >/dev/null 2>&1 && break; sleep 0.2; done
sleep 0.5
while read -r id ws layout; do
  [ -n "$id" ] || continue
  aerospace move-node-to-workspace --window-id "$id" "$ws" </dev/null
  case $layout in floating) l=floating;; *) l="tiling";; esac
  aerospace layout --window-id "$id" $l </dev/null
  case $layout in h_*|v_*) aerospace layout --window-id "$id" "$layout" </dev/null;; esac
done <<<"$windows" 2>/dev/null
aerospace workspace "$workspace" 2>/dev/null
[ -n "$focused" ] && aerospace focus --window-id "$focused" 2>/dev/null
exit 0
