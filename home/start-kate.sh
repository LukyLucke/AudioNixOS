#!/bin/sh
sleep 3
hyprctl dispatch 'hl.dsp.exec_cmd("[workspace 10 silent] kate -n /etc/nixos/configuration.nix")'
