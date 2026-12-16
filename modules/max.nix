{ inputs, pkgs, ... }: {
  environment.systemPackages = [
    inputs.max-messenger.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
