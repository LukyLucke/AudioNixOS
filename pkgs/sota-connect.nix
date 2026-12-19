{ lib, stdenv, fetchurl, dpkg, autoPatchelfHook, makeWrapper, wrapGAppsHook3
, gtk3, glib, libsecret, curl, libayatana-appindicator }:

stdenv.mkDerivation {
  pname = "sota-connect";
  version = "1.9.8";

  # Note: "latest" is a moving URL. If upstream publishes a new build, the hash stops matching.
  src = fetchurl {
    url = "https://sotacdn.net/releases/sota-connect/latest/sota-connect-linux-x64.deb";
    hash = "sha256-YVqFS68bbHJdUvPRK/MUT0zHAqrvp9cbfXRgYHUITXQ=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper wrapGAppsHook3 ];
  buildInputs = [ gtk3 glib libsecret curl libayatana-appindicator stdenv.cc.cc.lib ];
  # Loaded with dlopen at runtime, so they must be on the RPATH explicitly
  runtimeDependencies = [ libayatana-appindicator libsecret ];

  sourceRoot = ".";
  unpackPhase = "dpkg-deb -x $src .";
  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;
  autoPatchelfIgnoreMissingDeps = [ "libjvm.so" "libjawt.so" ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/libexec/sota-connect $out/share/applications
    cp -r usr/lib/sota-connect $out/lib/
    cp usr/libexec/sota-connect/kittend $out/libexec/sota-connect/
    if [ -d usr/share ]; then cp -r usr/share/. $out/share/; fi
    install -Dm644 usr/lib/sota-connect/org.interhive.sota.connect.desktop \
      $out/share/applications/org.interhive.sota.connect.desktop
    runHook postInstall
  '';

  postFixup = ''
    makeWrapper $out/lib/sota-connect/sotavpn $out/bin/sotavpn "''${gappsWrapperArgs[@]}"
  '';

  meta = {
    description = "Sota Connect VPN client and daemon";
    homepage = "https://sotavpn.net/";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "sotavpn";
  };
}
