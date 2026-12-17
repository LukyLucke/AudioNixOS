{ ... }: {
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          leftcontrol = "leftmeta";
          leftmeta = "overload(control, f24)";
          rightcontrol = "rightmeta";
          rightmeta = "overload(rcmd, f23)";
        };
        control = { c = "C-insert"; };
        meta = { c = "C-c"; };
        "rcmd:C" = { down = "pagedown"; up = "pageup"; };
      };
    };
  };
}
