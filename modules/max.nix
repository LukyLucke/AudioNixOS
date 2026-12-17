{ inputs, pkgs, ... }: {
  # Install the MAX messenger from the flake input defined in flake.nix
  environment.systemPackages = [
    inputs.max-messenger.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
