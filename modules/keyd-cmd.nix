{ pkgs, ... }: {
  # Lets your user talk to the keyd socket (needed by keyd-application-mapper).
  users.groups.keyd = { };
  users.users.uniarm.extraGroups = [ "keyd" ];
  environment.systemPackages = [ pkgs.keyd ];

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          leftcontrol = "leftmeta";
          leftmeta = "overload(control, f24)";
          rightcontrol = "rightmeta";
          rightmeta = "overload(rcmd, f24)";
        };
        control = { c = "C-insert"; };
        meta = { c = "C-c"; };
        "rcmd:C" = { down = "pagedown"; up = "pageup"; };
      };
    };
  };
}
