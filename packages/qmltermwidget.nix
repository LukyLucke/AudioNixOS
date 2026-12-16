# Location: packages/ = custom-built apps (where to get them and how to build them).
# Edit this file only when updating the app's version or source.
{
  lib,
  stdenv,
  qmake,
  qtbase,
  qtdeclarative,
}:

stdenv.mkDerivation {
  pname = "qmltermwidget";
  version = "unstable-2026-12-02";

  src = ./qmltermwidget;

  # QMLTermWidget is a QML library, not a standalone application.
  dontWrapQtApps = true;

  # Do not run qmake's generated `make install`.
  # Its install rules attempt to write into Qt's read-only Nix store path.
  dontUseQmakeInstall = true;

  nativeBuildInputs = [
    qmake
  ];

  buildInputs = [
    qtbase
    qtdeclarative
  ];

  qmakeFlags = [
    "PREFIX=$(out)"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/qt-6/qml"
    cp -r "./QMLTermWidget" "$out/lib/qt-6/qml/"

    runHook postInstall
  '';

  meta = with lib; {
    description = "QML port of qtermwidget";
    homepage = "https://github.com/Swordfish90/qmltermwidget";
    license = licenses.gpl2Plus;
    platforms = platforms.linux;
  };
}
