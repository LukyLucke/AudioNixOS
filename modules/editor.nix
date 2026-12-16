{ pkgs, lib, ... }:
{
  programs.nano.enable = false;
  environment.systemPackages = [ pkgs.micro ];
  environment.variables = {
    EDITOR = lib.mkForce "micro";
    VISUAL = lib.mkForce "micro";
  };
}
