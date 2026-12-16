{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/8c5f4a7eea85fbc561588082cbc4da65305f3cda";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { self, nixpkgs, nixos-hardware, home-manager, ... }: {
    nixosConfigurations.Unibook = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        nixos-hardware.nixosModules.apple-macbook-pro-11-5
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "hm-bak";
          home-manager.users.uniarm = import ./modules/home.nix;
        }
      ];
    };
  };
}
