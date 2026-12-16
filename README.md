# NixOS config: Unibook (MacBook, Hyprland)

Edit a file, then apply it with:  sudo nixos-rebuild switch --flake .#Unibook

| Path             | What it is                                                 |
|------------------|------------------------------------------------------------|
| flake.nix        | Entry point. Lists which files make up the system.         |
| hosts/macbook/   | Laptop-specific settings (hardware, boot, main packages).  |
| modules/         | One feature per file (editor, thermal, max, home, ...).    |
| packages/        | Custom-built apps (happ, qmltermwidget, hyprwinwrap).      |
| home/            | Your user settings (hyprland.lua, hypridle.conf, ...).     |
| scripts/         | Helper commands, installed to ~/.local/bin.                |
| archive/         | Old files not used by the system. Safe to delete.          |
| WaySwitch/       | Separate bundled project. Leave alone.                     |

Window sizes come from scripts/popout-geom (screen percentages).
Restore point: git checkout backup-pre-reorg
