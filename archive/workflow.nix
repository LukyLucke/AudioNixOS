# ARCHIVED: not imported by flake.nix, so it has no effect on the system.
# Kept for reference. Safe to delete.
{ config, pkgs, lib, ... }:

let
  unstable = import
    (builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixpkgs-unstable.tar.gz")
    { config = config.nixpkgs.config; };

  qmltermwidgetPkg = pkgs.qt6Packages.callPackage ../packages/qmltermwidget.nix { };
  hyprwinwrapPkg = pkgs.callPackage ../packages/hyprwinwrap.nix {
    hyprland = unstable.hyprland;
    hyprlandPlugins = unstable.hyprlandPlugins;
  };

  # Every file under user-files becomes a symlink in $HOME, as before.
  userFiles = ./user-files;
  rels = map (p: lib.removePrefix "${toString userFiles}/" (toString p))
             (lib.filesystem.listFilesRecursive userFiles);
  esc = lib.replaceStrings [ "%" ] [ "%%" ];
  ancestors = d: if d == "." || d == "" then [ ]
                 else ancestors (builtins.dirOf d) ++ [ d ];
  allDirs = lib.unique (lib.concatMap ancestors (map builtins.dirOf rels));
in
{
  imports = [
    ../packages/happ.nix
    ../WaySwitch/packaging/nix/module.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # ---- Hyprland (unstable, needed for hyprland.lua) ----
  programs.hyprland = {
    withUWSM = false;
    package = unstable.hyprland;
    portalPackage = unstable.xdg-desktop-portal-hyprland;
  };
  xdg.portal.extraPortals = lib.mkForce [ pkgs.xdg-desktop-portal-gtk ];

  programs.dms-shell = {
    enable = true;
    package = unstable.dux-shell;
    systemd.enable = true;
    enableSystemMonitoring = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    quickshell.package = unstable.quickshell;
  };

  # ---- Konsole / Kate defaults ----
  xdg.terminal-exec.settings.default = lib.mkForce [ "org.kde.konsole.desktop" ];
  environment.variables.EDITOR = lib.mkForce "kate";
  environment.variables.VISUAL = lib.mkForce "kate";
  xdg.mime.defaultApplications = {
    "text/plain" = "org.kde.kate.desktop";
    "text/markdown" = "org.kde.kate.desktop";
    "text/x-python" = "org.kde.kate.desktop";
    "text/x-csrc" = "org.kde.kate.desktop";
    "text/x-c++src" = "org.kde.kate.desktop";
    "text/x-java" = "org.kde.kate.desktop";
    "text/x-shellscript" = "org.kde.kate.desktop";
    "application/json" = "org.kde.kate.desktop";
    "application/xml" = "org.kde.kate.desktop";
    "application/x-yaml" = "org.kde.kate.desktop";
    "application/x-shellscript" = "org.kde.kate.desktop";
  };

  environment.sessionVariables = {
    QML_IMPORT_PATH = "/run/current-system/sw/lib/qt-6/qml";
    QML2_IMPORT_PATH = "/run/current-system/sw/lib/qt-6/qml";
  };

  # ---- Services ----
  services.libinput.enable = true;
  services.wayswitch.enable = true;
  services.blueman.enable = true;
  security.rtkit.enable = true;
  programs.wireshark = { enable = true; dumpcap.enable = true; };
  services.gnome.gnome-keyring.enable = true;
  programs.seahorse.enable = true;
  fonts.packages = with pkgs; [ terminus_font nerd-fonts.terminess-ttf ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc openssl zlib libGL libxkbcommon wayland vulkan-loader
      libdrm mesa fontconfig freetype glib gtk3 cairo pango gdk-pixbuf
    ];
  };

  security.pam.loginLimits = [
    { domain = "@audio"; type = "-"; item = "rtprio";  value = "95"; }
    { domain = "@audio"; type = "-"; item = "memlock"; value = "unlimited"; }
    { domain = "uniarm"; type = "-"; item = "rtprio";  value = "95"; }
    { domain = "uniarm"; type = "-"; item = "memlock"; value = "unlimited"; }
  ];

  users.users.uniarm.extraGroups = [ "render" "wireshark" ];

  # ---- Hyprland Lua config, session scripts, user files ----
  environment.etc."hypr/hyprland-user.lua".source = ./hyprland.lua;
  environment.etc."hypr/hypr-session-save.sh" = { source = ../hypr-session-save.sh; mode = "0755"; };
  environment.etc."hypr/hypr-session-restore.sh" = { source = ../hypr-session-restore.sh; mode = "0755"; };
  environment.etc."hypr/hypr-session-loop.sh" = { source = ../hypr-session-loop.sh; mode = "0755"; };
  environment.etc."hypr/user".source = ./user-files;

  systemd.tmpfiles.rules =
    [ "d /home/uniarm/.config 0755 uniarm users -"
      "d /home/uniarm/.local 0755 uniarm users -" ]
    ++ map (d: "d /home/uniarm/${esc d} - uniarm users -") allDirs
    ++ [
      "L+ /home/uniarm/.config/hypr/hyprland.lua - - - - /etc/hypr/hyprland-user.lua"
      "L+ /home/uniarm/.local/bin/hypr-session-save - - - - /etc/hypr/hypr-session-save.sh"
      "L+ /home/uniarm/.local/bin/hypr-session-restore - - - - /etc/hypr/hypr-session-restore.sh"
      "L+ /home/uniarm/.local/bin/hypr-session-loop - - - - /etc/hypr/hypr-session-loop.sh"
    ]
    ++ map (r: "L+ /home/uniarm/${esc r} - - - - /etc/hypr/user/${esc r}") rels;

  system.activationScripts.backupHyprlandLua = ''
    BACKUP_DIR="/etc/nixos/backups/lua-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    cp /etc/nixos/hyprland.lua "$BACKUP_DIR/" 2>/dev/null || true
    cp /etc/nixos/workflow.nix "$BACKUP_DIR/" 2>/dev/null || true
  '';

  # ---- Packages ----
  environment.systemPackages = with pkgs; [
    libnotify python3 jq wofi hyprshell pcmanfm-qt
    kdePackages.kate kdePackages.konsole
    hyprwinwrapPkg qmltermwidgetPkg
    qbittorrent mission-center cpu-x lm_sensors
    pavucontrol pulsemixer ardour carla qjackctl audacity
    lutris vulkan-tools antimicrox
    tcpdump traceroute mtr iperf3 nmap dig whois curl wget socat netcat
    ethtool iw openssl openssh putty w3m wireshark tshark termshark spoofdpi
    # Not in the bundle, enable after copying the files:
    # renoise (needs /etc/nixos/renoise/rns_354_linux_x86_64.tar.gz)
    # (pkgs.callPackage /etc/nixos/nixos-max/max.nix {})
  ];
}
