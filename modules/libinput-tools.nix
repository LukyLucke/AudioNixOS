{ pkgs, ... }:
{
  # libinput command-line tools, e.g. libinput list-devices and libinput debug-events for debugging the touchpad and keyboard
  environment.systemPackages = [ pkgs.libinput ];
}
