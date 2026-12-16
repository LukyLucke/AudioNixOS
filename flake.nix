{
  inputs = {
    max-messenger.url = "github:spiage/max-messenger";
    max-messenger.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs.url = "github:NixOS/nixpkgs/8c5f4a7eea85fbc561588082cbc4da65305f3cda";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/c555305170f8bdcc9d420912c04cdf3d6d61d08c";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs@{ self, nixpkgs, nixos-hardware, home-manager, ... }: {
    nixosConfigurations.Unibook = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [ ./modules/max.nix
        ./hosts/macbook
        ./modules/libinput-tools.nix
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
