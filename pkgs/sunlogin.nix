{
  stdenv,
  lib,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  gtk3,
  libX11,
  libXfixes,
  libXrandr,
  libxcb,
  libepoxy,
  libxcrypt-legacy,
  libayatana-appindicator,
  libnotify,
  util-linux,
  webkitgtk_4_1,
  zlib,
}:
let
  desktopItem = makeDesktopItem {
    name = "sunlogin";
    desktopName = "向日葵 (Sunlogin)";
    exec = "sunlogin";
    icon = "sunlogin";
    categories = [ "Network" "RemoteAccess" ];
  };
in
stdenv.mkDerivation rec {
  pname = "sunlogin";
  version = "16.6.0.32198";
  src = fetchurl {
    url = "https://dw.oray.com/sl/linux/awesun_${version}_amd64.deb";
    hash = "sha256-dtLVNEE6WKi79cV3teYXjj6vimhTBMAnrwL6TpItVjk=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper ];
  buildInputs = [
    stdenv.cc.cc.lib gtk3 libX11 libXfixes libXrandr libxcb libepoxy
    libxcrypt-legacy libayatana-appindicator libnotify util-linux webkitgtk_4_1 zlib
  ];
  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" unpacked
    cd unpacked/usr/local/awesun
    install -d "$out/libexec/sunlogin" "$out/share/applications"
    cp -r awesun data lib "$out/libexec/sunlogin/"
    install -d "$out/libexec/sunlogin/bin/plugins"
    install -m755 bin/awesun bin/awesun_desktop "$out/libexec/sunlogin/bin/"
    for plugin in bin/plugins/*.so; do
      case "$plugin" in
        */sl-client-*) continue ;;
      esac
      install -m755 "$plugin" "$out/libexec/sunlogin/bin/plugins/"
    done
    install -Dm644 awesun.png "$out/share/pixmaps/sunlogin.png"
    ln -s "${desktopItem}/share/applications/sunlogin.desktop" "$out/share/applications/sunlogin.desktop"
    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath "$out/libexec/sunlogin/lib"
    makeWrapper "$out/libexec/sunlogin/awesun" "$out/bin/sunlogin" \
      --set GDK_BACKEND x11 \
      --prefix PATH : "${lib.makeBinPath [ libnotify ]}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ webkitgtk_4_1 libayatana-appindicator ]}"
  '';

  meta = {
    description = "Oray Sunlogin graphical remote-control client";
    homepage = "https://sunlogin.oray.com/download/linux/";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "sunlogin";
  };
}
