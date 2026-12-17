{ lib, ... }:
let
  # Folder with your helper scripts
  dir = ../scripts;
  # Ignore backup (.bak) and .unused files
  skip = n: lib.hasSuffix ".bak" n || lib.hasSuffix ".unused" n;
  # Names of all regular files in scripts/ except the skipped ones
  names = lib.filter (n: !(skip n))
    (builtins.attrNames (lib.filterAttrs (_: t: t == "regular") (builtins.readDir dir)));
in {
  # Your user name and home folder
  home.username = "uniarm";
  home.homeDirectory = "/home/uniarm";
  # The Home Manager version this config started with; do not change it later
  home.stateVersion = "24.05";
  # Silences a warning about mismatched release versions
  home.enableNixpkgsReleaseCheck = false;

  # Put every script into ~/.local/bin and make it executable
  home.file = builtins.listToAttrs (map (n: {
    name = ".local/bin/${n}";
    value = { source = dir + "/${n}"; executable = true; };
  }) names);
}
