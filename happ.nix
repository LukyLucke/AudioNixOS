{ ... }:
{
  imports = [ ./happ-nixos/happ-module.nix ];

  services.happ.enable = true;
  services.happ.forceXwayland = true;
}
