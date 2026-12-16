# Location: packages/ = custom-built apps (where to get them and how to build them).
# Edit this file only when updating the app's version or source.
{ ... }:
{
  imports = [ ./happ-nixos/happ-module.nix ];

  services.happ.enable = true;
  services.happ.forceXwayland = true;
}
