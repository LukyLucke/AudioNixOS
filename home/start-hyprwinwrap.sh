#!/usr/bin/env bash
for dir in "$XDG_RUNTIME_DIR"/hypr/*; do
  [ -d "$dir" ] || continue
  export HYPRLAND_INSTANCE_SIGNATURE="${dir##*/}"
  if hyprctl version >/dev/null 2>&1; then
    break
  fi
done

for i in {1..60}; do
  hyprctl version >/dev/null 2>&1 && break
  sleep 0.5
done

hyprctl plugin load /run/current-system/sw/lib/libhyprwinwrap.so
hyprctl plugin load /run/current-system/sw/lib/libhyprbars.so
hyprctl reload
sleep 1

pgrep -x cool-retro-term >/dev/null || cool-retro-term &

sleep 1
