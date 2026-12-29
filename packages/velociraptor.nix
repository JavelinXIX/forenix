{ pkgs }:

# The upstream MUSL release is statically linked and runs on NixOS as-is.
pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "velociraptor";
  version = "0.77.6";

  src = pkgs.fetchurl {
    url = "https://github.com/Velocidex/velociraptor/releases/download/v${finalAttrs.version}/velociraptor-v${finalAttrs.version}-linux-amd64-musl.gz";
    sha256 = "468ad9e708e30155d3616d02ab50d9e5031d2b28b42cf6c456cc6761b43fbf5d";
  };

  nativeBuildInputs = [ pkgs.gzip ];
  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    gzip -dc "$src" > "$out/bin/velociraptor"
    chmod +x "$out/bin/velociraptor"
    runHook postInstall
  '';

  meta = {
    description = "Velociraptor digital forensics and incident response toolkit";
    homepage = "https://docs.velociraptor.app/";
    mainProgram = "velociraptor";
    license = pkgs.lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
  };
})
