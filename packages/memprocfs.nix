{ pkgs }:
let
  version = "5.19.8";
  binary = pkgs.fetchurl {
    url = "https://github.com/ufrisk/MemProcFS/releases/download/v5_archive/MemProcFS_files_and_binaries_v5.19.8-linux_x64-20261227.tar.gz";
    sha256 = "351b8de1cf96fc816a038a337a8220ffcdf4789677b4da50d40aa5a73545e4e2";
  };
in
pkgs.stdenv.mkDerivation {
  pname = "memprocfs";
  inherit version;
  src = pkgs.fetchurl {
    url = "https://codeload.github.com/ufrisk/MemProcFS/tar.gz/6612bf8a732003b23f88a034e201b295d457cf9c";
    name = "memprocfs-5.19.8.tar.gz";
    sha256 = "d100f2d21d29f902ca8fe1667f5476694f09c774777f560799e23712a982c438";
  };
  patches = [ ./patches/memprocfs-fuse3.patch ];
  nativeBuildInputs = [ pkgs.pkg-config pkgs.autoPatchelfHook pkgs.makeWrapper ];
  buildInputs = [ pkgs.fuse3 pkgs.libusb1 pkgs.openssl pkgs.stdenv.cc.cc.lib ];
  enableParallelBuilding = true;
  # The prebuilt LeechCore library uses libusb; expose it to the frontend
  # linker's transitive dependency search before autoPatchelf runs.
  env.NIX_LDFLAGS = "-rpath-link ${pkgs.lib.getLib pkgs.libusb1}/lib";
  buildPhase = ''
    runHook preBuild
    mkdir -p release files
    tar -xzf ${binary} -C release
    cp release/{vmm,leechcore}.so files/
    # The official release CLI links to FUSE 2. Rebuild only the thin
    # mount frontend against FUSE 3 with the matching upstream source.
    make -C memprocfs -j"$NIX_BUILD_CORES"
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    app="$out/libexec/memprocfs"
    mkdir -p "$app" "$out/bin"
    cp -r release/. "$app/"
    install -m755 files/memprocfs "$app/memprocfs"
    # Forenix is for offline file analysis. Omit optional acquisition
    # plugins, self-updater and OpenSSL 1.1 fallback binaries.
    rm -f "$app"/leechcore_device_*.so "$app"/leechcore_driver.so \
      "$app"/leechcore_ft601_driver_linux.so "$app"/libpdbcrust2.so "$app"/vmmyara2.so
    rm -rf "$app/plugins/pym_pluginupdater"
    makeWrapper "$app/memprocfs" "$out/bin/memprocfs" \
      --suffix PATH : "${pkgs.fuse3}/bin"
    makeWrapper ${pkgs.python313}/bin/python3 "$out/bin/memprocfs-python" \
      --set PYTHONPATH "$app" --set PYTHONNOUSERSITE 1
    runHook postInstall
  '';
  preFixup = ''
    addAutoPatchelfSearchPath "$out/libexec/memprocfs"
  '';
  meta = {
    description = "Memory dump analysis and virtual filesystem (FUSE 3 frontend)";
    homepage = "https://github.com/ufrisk/MemProcFS";
    license = pkgs.lib.licenses.agpl3Only;
    mainProgram = "memprocfs";
    platforms = [ "x86_64-linux" ];
  };
}
