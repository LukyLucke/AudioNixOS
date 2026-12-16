{ config, ... }:
let
  repo = "${config.home.homeDirectory}/nixos-config/home";
  link = f: config.lib.file.mkOutOfStoreSymlink "${repo}/${f}";
in {
  home.username = "uniarm";
  home.homeDirectory = "/home/uniarm";
  home.stateVersion = "24.05";

  xdg.configFile = {
    "hypr/hyprland.lua".source = link "hyprland.lua";
    "hypr/tildaz.lua".source = link "tildaz.lua";
    "hypr/tildaz.conf".source = link "tildaz.conf";
    "hypr/hypridle.conf".source = link "hypridle.conf";
    "hypr/show-desktop.py".source = link "show-desktop.py";
    "hypr/start-kate.sh".source = link "start-kate.sh";
    "hypr/start-hyprwinwrap.sh".source = link "start-hyprwinwrap.sh";
    "tildaz/config_0.toml".source = link "config_0.toml";
  };
}
