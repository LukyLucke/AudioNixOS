{
  lib,
  fetchFromGitHub,
  cmake,
  hyprland,
  hyprlandPlugins,
}:
hyprlandPlugins.mkHyprlandPlugin (finalAttrs: {
  pluginName = "hyprwinwrap";
  version = "unstable-2026-05-17";

  src = fetchFromGitHub {
    owner = "gen3vra";
    repo = "hyprwinwrap";
    rev = "main";
    hash = "sha256-zhFqQKcIqbKGB8mxrigvx+NfPt3SVXmapBsxO0aSmw0=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ hyprland ];

  meta = {
    description = "Display any Hyprland window as a desktop background";
    homepage = "https://github.com/gen3vra/hyprwinwrap";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
