{ lib, ... }:
{
  imports = [ ../../pkgs/sota-connect-nix ];
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "sota-connect" ];
  services.sota-connect = {
    enable = true;
    users = [ "uniarm" ];
  };
}
