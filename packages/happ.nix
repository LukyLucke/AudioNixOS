# Location: packages/ = custom-built apps (where to get them and how to build them).
# Edit this file only when updating the app's version or source.
{ ... }:
{
  # Pulls in the NixOS module that defines the services.happ options (packages/happ-nixos/)
  imports = [ ./happ-nixos/happ-module.nix ];

  # Turn the Happ app on
  services.happ.enable = true;
  # Run Happ through XWayland (the X11 compatibility layer) instead of native Wayland
  services.happ.forceXwayland = true;
}
