# ARCHIVED: not imported by flake.nix, so it has no effect on the system.
# Kept for reference. Safe to delete.
{ config, pkgs, lib, ... }:
let
  maxFlake = builtins.getFlake "github:spiage/max-messenger";
in
{
  environment.systemPackages = [
    maxFlake.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  services.flatpak.enable = true;
  services.gnome.gnome-keyring.enable = true;
}
