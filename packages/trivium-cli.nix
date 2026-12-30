{ pkgs }:

pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "trivium-cli";
  version = "0.8.0";
  src = pkgs.fetchurl {
    url = "https://github.com/sumeshi/trivium/releases/download/${finalAttrs.version}/trivium-cli-linux-x64-v${finalAttrs.version}.zip";
    sha256 = "0c24b90a05d156106369555b0d538dab81656ea6714c4bc48d03582a8206f9d4";
  };
  nativeBuildInputs = [ pkgs.unzip pkgs.autoPatchelfHook ];
  buildInputs = [ pkgs.stdenv.cc.cc.lib ];
  dontUnpack = true;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    unzip -q "$src" -d cli
    install -Dm755 cli/trivium-cli "$out/bin/trivium-cli"
    install -Dm644 cli/LICENSE "$out/share/licenses/trivium-cli/LICENSE"
    install -Dm644 cli/THIRD_PARTY_LICENSES.txt "$out/share/licenses/trivium-cli/THIRD_PARTY_LICENSES.txt"
    runHook postInstall
  '';
  meta = {
    description = "Standalone Trivium incident-response JSONL automation CLI";
    homepage = "https://github.com/sumeshi/trivium";
    license = pkgs.lib.licenses.mit;
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    mainProgram = "trivium-cli";
    platforms = [ "x86_64-linux" ];
  };
})
