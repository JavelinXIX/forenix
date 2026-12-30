{ pkgs, trivium-cli ? import ./trivium-cli.nix { inherit pkgs; } }:

let
  version = "0.8.0";
  base = "https://github.com/sumeshi/trivium/releases/download/${version}";
in
pkgs.stdenv.mkDerivation {
  pname = "trivium";
  inherit version;
  src = pkgs.fetchurl {
    url = "${base}/trivium-linux-x64-v${version}.deb";
    sha256 = "e12286320af2559acea571accb62f4fd8748d17525983565ac99f57ea7372646";
  };

  nativeBuildInputs = with pkgs; [ dpkg autoPatchelfHook wrapGAppsHook3 makeWrapper ];
  buildInputs = with pkgs; [
    gtk3 gdk-pixbuf cairo glib dbus webkitgtk_4_1 libsoup_3
    glib-networking gsettings-desktop-schemas stdenv.cc.cc.lib
  ];
  dontUnpack = true;
  dontBuild = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" deb
    mkdir -p "$out"
    cp -r deb/usr/. "$out/"
    ln -s ${trivium-cli}/bin/trivium-cli "$out/bin/trivium-cli"
    mkdir -p "$out/share/licenses"
    ln -s ${trivium-cli}/share/licenses/trivium-cli "$out/share/licenses/trivium-cli"
    ln -s trivium-desktop "$out/bin/trivium"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/trivium-desktop" "''${gappsWrapperArgs[@]}"
  '';

  meta = {
    description = "Desktop incident-response log viewer and standalone JSONL automation CLI";
    homepage = "https://github.com/sumeshi/trivium";
    license = pkgs.lib.licenses.mit;
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    mainProgram = "trivium";
    platforms = [ "x86_64-linux" ];
  };
}
