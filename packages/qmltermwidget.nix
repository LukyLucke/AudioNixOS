# Location: packages/ = custom-built apps (where to get them and how to build them).
# Edit this file only when updating the app's version or source.
{
  lib,
  stdenv,
  qmake,
  qtbase,
  qtdeclarative,
}:

# Generic recipe for building a package from source with the standard steps
stdenv.mkDerivation {
  # Package name
  pname = "qmltermwidget";
  # Version label
  version = "unstable-2026-12-02";

  # The source code is the local copy in packages/qmltermwidget/ (not downloaded)
  src = ./qmltermwidget;

  # QMLTermWidget is a QML library, not a standalone application.
  dontWrapQtApps = true;

  # Do not run qmake's generated `make install`.
  # Its install rules attempt to write into Qt's read-only Nix store path.
  dontUseQmakeInstall = true;

  # Build tools: qmake generates the build files
  nativeBuildInputs = [
    qmake
  ];

  # Qt libraries it is built against
  buildInputs = [
    qtbase
    qtdeclarative
  ];

  # Tell qmake to use this package's output folder as the install prefix
  qmakeFlags = [
    "PREFIX=$(out)"
  ];

  # Manual install step: copy the finished QMLTermWidget module into lib/qt-6/qml, where QML_IMPORT_PATH points (see hosts/macbook/default.nix)
  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/qt-6/qml"
    cp -r "./QMLTermWidget" "$out/lib/qt-6/qml/"

    runHook postInstall
  '';

  # Information shown by Nix; does not affect the build
  meta = with lib; {
    description = "QML port of qtermwidget";
    homepage = "https://github.com/Swordfish90/qmltermwidget";
    license = licenses.gpl2Plus;
    platforms = platforms.linux;
  };
}
