#!/bin/sh
# Wait for Hyprland to finish starting
sleep 3
# Open Kate on workspace 10 (silent = without switching to it)
hyprctl dispatch 'hl.dsp.exec_cmd("[workspace 10 silent] kate -n /etc/nixos/configuration.nix")'
