# Location: packages/ = custom-built apps (where to get them and how to build them).
# Edit this file only when updating the app's version or source.
{
  lib,
  fetchFromGitHub,
  cmake,
  hyprland,
  hyprlandPlugins,
}:
# Helper from nixpkgs that builds a Hyprland plugin against a matching Hyprland version
hyprlandPlugins.mkHyprlandPlugin (finalAttrs: {
  # Name of the plugin; the built file is libhyprwinwrap.so (loaded by home/start-hyprwinwrap.sh)
  pluginName = "hyprwinwrap";
  # Only a label (a date), because the source is a moving branch
  version = "unstable-2026-05-17";

  # Download the plugin source from GitHub (gen3vra/hyprwinwrap)
  src = fetchFromGitHub {
    owner = "gen3vra";
    repo = "hyprwinwrap";
    # WARNING: main is a moving branch. If upstream changes it, the hash below stops matching and the build fails. Pin a specific commit to make this stable.
    rev = "main";
    # Fingerprint of the source: Nix rejects the download if it does not match. When updating, set an empty hash, rebuild, and copy the correct hash from the error message.
    hash = "sha256-zhFqQKcIqbKGB8mxrigvx+NfPt3SVXmapBsxO0aSmw0=";
  };

  # Tools needed only while building (cmake)
  nativeBuildInputs = [ cmake ];
  # Libraries needed to compile against: the Hyprland headers
  buildInputs = [ hyprland ];

  # Information shown by Nix (description, license, platform); does not affect the build
  meta = {
    description = "Display any Hyprland window as a desktop background";
    homepage = "https://github.com/gen3vra/hyprwinwrap";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
