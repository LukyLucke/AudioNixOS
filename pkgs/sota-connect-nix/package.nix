# Sota Connect, repackaged from the .deb that CI builds (build-linux-*-release).
# Not a source build: the Flutter bundle and KittenCore's kittend are the very
# binaries that passed the install tests; only their library lookup is
# rewritten for the Nix store.
#
# The .deb comes from ./sources.nix (url + SRI hash per system); `deb` replaces
# it with a local file (CI checks the .deb it just built that way).
{
  lib,
  stdenv,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  gtk3,
  glib,
  libayatana-appindicator,
  libayatana-indicator,
  ayatana-ido,
  libdbusmenu-gtk3,
  libsecret,
  curl,
  zlib,
  fetchurl,
  sources ? import ./sources.nix,
  deb ? null,
  version ? sources.version,
}:
let
  system = stdenv.hostPlatform.system;
in
stdenv.mkDerivation {
  pname = "sota-connect";
  inherit version;
  src =
    if deb != null then
      deb
    else
      fetchurl (sources.${system} or (throw "sota-connect: no .deb for ${system}"));

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    glib
    libsecret
    curl
    zlib
    stdenv.cc.cc.lib
    # libtray_manager_plugin.so is linked against these.
    libayatana-appindicator
    libayatana-indicator
    ayatana-ido
    libdbusmenu-gtk3
  ];

  # libdartjni.so (dart:jni, Android/desktop JVM bridge) wants a JVM the app
  # never loads on Linux.
  autoPatchelfIgnoreMissingDeps = [
    "libjawt.so"
    "libjvm.so"
  ];

  # Loaded with dlopen (tray icon, secure storage), so not in DT_NEEDED;
  # autoPatchelf puts them on the rpath.
  runtimeDependencies = [
    libayatana-appindicator
    libsecret
    curl
  ];

  dontWrapGApps = true; # only the GUI binary is wrapped, below — not kittend
  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/libexec $out/bin $out/share
    cp -r usr/lib/sota-connect $out/lib/sota-connect
    cp -r usr/libexec/sota-connect $out/libexec/sota-connect
    cp -r usr/share/icons $out/share/icons
    # 1.9+: the app reads the packaging format from this file to pick its
    # update path. It says `deb`, which is false here: nix updates the package.
    # `nix` turns in-app update checks off (LinuxPkg.nix, MR !322); builds
    # that predate it read an unknown kind the same as a missing file.
    echo nix > $out/lib/sota-connect/package-kind
    chmod +x $out/lib/sota-connect/sotavpn $out/libexec/sota-connect/kittend

    mkdir -p $out/share/applications
    substitute usr/share/applications/org.interhive.sota.connect.desktop \
      $out/share/applications/org.interhive.sota.connect.desktop \
      --replace-fail "Exec=/usr/bin/sotavpn" "Exec=$out/bin/sotavpn"

    runHook postInstall
  '';

  # The Flutter bundle carries its own libs (lib/*.so beside the binary).
  preFixup = ''
    addAutoPatchelfSearchPath $out/lib/sota-connect/lib
  '';

  # libninelives.so is opened by bare name (DynamicLibrary.open), so it is in
  # nobody's DT_NEEDED and autoPatchelf leaves no rpath that reaches it: the
  # bundle's own lib directory has to be on the loader path.
  postFixup = ''
    wrapProgram $out/lib/sota-connect/sotavpn \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : "$out/lib/sota-connect/lib"
    ln -s $out/lib/sota-connect/sotavpn $out/bin/sotavpn
  '';

  meta = {
    description = "Sota Connect VPN client (repackaged official .deb)";
    homepage = "https://sotavpn.net/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "sotavpn";
  };
}
