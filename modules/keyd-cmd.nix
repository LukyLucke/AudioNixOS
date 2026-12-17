{ ... }: {
  # keyd remaps keys at a low level, so it works in every app and on Wayland
  services.keyd = {
    enable = true;
    keyboards.default = {
      # Apply to every keyboard
      ids = [ "*" ];
      settings = {
        main = {
          # Mac-style swap: the physical Ctrl key sends Super, and the Cmd key sends Ctrl while held
          leftcontrol = "leftmeta";
          # Left Cmd: held = Ctrl, quick tap = F24 (Hyprland uses F24 to open Spotlight)
          leftmeta = "overload(control, f24)";
          # Same swap on the right side
          rightcontrol = "rightmeta";
          # Right Cmd: held = the rcmd layer below, quick tap = F23 (Hyprland uses F23 to toggle the dock)
          rightmeta = "overload(rcmd, f23)";
        };
        # While Cmd is held: Cmd+C sends Ctrl+Insert, which copies in terminals without interrupting programs
        control = { c = "C-insert"; };
        # While the physical Ctrl key is held: Ctrl+C sends a normal Ctrl+C (interrupt in the terminal)
        meta = { c = "C-c"; };
        # While the right Cmd is held: Down = Page Down, Up = Page Up
        "rcmd:C" = { down = "pagedown"; up = "pageup"; };
      };
    };
  };
}
