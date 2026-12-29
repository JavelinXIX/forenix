{ pkgs }:
pkgs.stdenv.mkDerivation {
  pname = "libesedb";
  version = "20260704";
  src = pkgs.fetchurl {
    url = "https://github.com/libyal/libesedb/releases/download/20260704/libesedb-experimental-20260704.tar.gz";
    sha256 = "78f5e4cd11b551e673db270a9d40abf3c8ec8523b91939a9251ca80ee5a83bd1";
  };
  nativeBuildInputs = [ pkgs.pkg-config ];
  configureFlags = [ "--disable-python" ];
  enableParallelBuilding = true;
  meta = {
    description = "Windows Extensible Storage Engine database tools";
    homepage = "https://github.com/libyal/libesedb";
    license = pkgs.lib.licenses.lgpl3Plus;
    mainProgram = "esedbinfo";
    platforms = [ "x86_64-linux" ];
  };
}
