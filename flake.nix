{
  # Where packages and modules come from (versions are pinned in flake.lock)
  inputs = {
    # MAX messenger, taken from a community flake
    max-messenger.url = "github:spiage/max-messenger";
    max-messenger.inputs.nixpkgs.follows = "nixpkgs";
    # Main package set, pinned to one exact commit so updates happen only when you choose
    nixpkgs.url = "github:NixOS/nixpkgs/8c5f4a7eea85fbc561588082cbc4da65305f3cda";
    # Newer (unstable) packages, for programs that need a newer version
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/c555305170f8bdcc9d420912c04cdf3d6d61d08c";
    # Ready-made hardware tweaks for specific laptops (used below for the MacBook Pro 11,5)
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    # Home Manager manages your per-user settings and files (like the scripts in ~/.local/bin)
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  # What this flake builds: the full system configuration
  outputs = inputs@{ self, nixpkgs, nixos-hardware, home-manager, ... }: {
    # The machine is called Unibook; rebuild it with: sudo nixos-rebuild switch --flake '.#Unibook'
    nixosConfigurations.Unibook = nixpkgs.lib.nixosSystem {
      # CPU type: 64-bit Intel/AMD
      system = "x86_64-linux";
      # Passes the inputs above to every module, so they can use e.g. inputs.max-messenger
      specialArgs = { inherit inputs; };
      # The list of configuration files that make up the system
      modules = [ ./modules/max.nix
        ./hosts/macbook
        ./modules/libinput-tools.nix
        # Hardware tweaks for the MacBook Pro 11,5
        nixos-hardware.nixosModules.apple-macbook-pro-11-5
        # Turns on Home Manager inside the system config
        home-manager.nixosModules.home-manager
        {
          # Use the same package set as the system (no second copy)
          home-manager.useGlobalPkgs = true;
          # Install the user's packages into the user profile
          home-manager.useUserPackages = true;
          # If Home Manager would overwrite an existing file, it keeps the old one with this ending
          home-manager.backupFileExtension = "hm-bak";
          # Settings for the user uniarm live in modules/home.nix
          home-manager.users.uniarm = import ./modules/home.nix;
        }
      ];
    };
  };
}
