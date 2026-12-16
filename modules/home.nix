{ lib, ... }:
let
  dir = ../scripts;
  skip = n: lib.hasSuffix ".bak" n || lib.hasSuffix ".unused" n || lib.hasPrefix "hypr-session-" n;
  names = lib.filter (n: !(skip n))
    (builtins.attrNames (lib.filterAttrs (_: t: t == "regular") (builtins.readDir dir)));
in {
  home.username = "uniarm";
  home.homeDirectory = "/home/uniarm";
  home.stateVersion = "24.05";
  home.enableNixpkgsReleaseCheck = false;

  home.file = builtins.listToAttrs (map (n: {
    name = ".local/bin/${n}";
    value = { source = dir + "/${n}"; executable = true; };
  }) names);
}
