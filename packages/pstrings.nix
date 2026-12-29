{ pkgs }:

pkgs.stdenvNoCC.mkDerivation rec {
  pname = "pstrings";
  version = "0.1.46";
  src = pkgs.fetchurl {
    url = "https://github.com/herosi/pstrings/releases/download/v${version}/pstrings-v${version}-x86_64-unknown-linux-gnu.tar.gz";
    sha256 = "8b0ec735a5a5a540ce88572d46185ee543eb3e23ce6c9a0d93a00a18ba97acfb";
  };
  licenseFile = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/herosi/pstrings/1f6b267e8b484fe191aa8f613bf30cf969388a55/LICENSE";
    sha256 = "75ae1d22266154396096fe005a02a9b0d3aac39005ba86417e49b3ebedf28f8f";
  };
  nativeBuildInputs = [ pkgs.autoPatchelfHook ];
  buildInputs = [ pkgs.stdenv.cc.cc.lib ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 pstrings "$out/bin/pstrings"
    install -Dm644 "$licenseFile" "$out/share/licenses/pstrings/LICENSE"
    runHook postInstall
  '';
  meta = {
    description = "Parallel ASCII and Unicode strings extraction from large evidence files";
    homepage = "https://github.com/herosi/pstrings";
    license = pkgs.lib.licenses.mit;
    mainProgram = "pstrings";
    platforms = [ "x86_64-linux" ];
  };
}
