{ pkgs, lib, ... }:
{
  # Turn off the default nano editor
  programs.nano.enable = false;
  # Install micro, a simple terminal editor (Ctrl+S saves, Ctrl+Q quits)
  environment.systemPackages = [ pkgs.micro ];
  # Programs that need a text editor will open micro (mkForce beats other modules' defaults)
  environment.variables = {
    EDITOR = lib.mkForce "micro";
    VISUAL = lib.mkForce "micro";
  };
}
