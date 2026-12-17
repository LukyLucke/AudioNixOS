#!/usr/bin/env bash
# Find the running Hyprland session so hyprctl talks to it
for dir in "$XDG_RUNTIME_DIR"/hypr/*; do
  [ -d "$dir" ] || continue
  export HYPRLAND_INSTANCE_SIGNATURE="${dir##*/}"
  if hyprctl version >/dev/null 2>&1; then
    break
  fi
done

# Wait up to about 30 seconds for Hyprland to be ready
for i in {1..60}; do
  hyprctl version >/dev/null 2>&1 && break
  sleep 0.5
done

# Plugin hyprwinwrap: lets a normal window act as the desktop background
hyprctl plugin load /run/current-system/sw/lib/libhyprwinwrap.so
# Plugin hyprbars: title bars with window buttons
hyprctl plugin load /run/current-system/sw/lib/libhyprbars.so
# Re-read the config so settings that need the plugins (title bar buttons) apply
hyprctl reload
sleep 1

# Start Cool Retro Term only if it is not already running
pgrep -x cool-retro-term >/dev/null || cool-retro-term &

sleep 1
