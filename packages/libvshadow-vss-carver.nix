{ pkgs }:
let
  # The upstream fork does not vendor its libyal dependencies. Reuse the
  # contemporaneous official 2020 source distribution's bundled C libraries.
  libyalBundle = pkgs.fetchurl {
    url = "https://files.pythonhosted.org/packages/43/91/fc5c2eb94026c9977a9429386289ed4ca42c766bedea7ba66f321137c9b9/libvshadow-python-20201222.tar.gz";
    sha256 = "2ed6da9c9e14dd66c200b694ba9ebb4f950a13db177a9c7d9bc153fdb831efa0";
  };
in
pkgs.stdenv.mkDerivation {
  pname = "libvshadow-vss-carver";
  version = "20191221-patched-20200312";
  src = pkgs.fetchurl {
    url = "https://codeload.github.com/mnrkbys/libvshadow-vss_carver/tar.gz/d3ebb0eaca3002535d0357b0ab4b235cf3fa48dd";
    name = "libvshadow-vss-carver-d3ebb0e.tar.gz";
    sha256 = "45f2372ec00c9c33b7db2c5cc740bc767d356af388548f6993e9f907690ce96f";
  };
  patches = [ ./patches/vshadow-fuse3.patch ];
  nativeBuildInputs = [ pkgs.autoreconfHook pkgs.pkg-config pkgs.gettext pkgs.makeWrapper ];
  buildInputs = [ pkgs.fuse3 ];
  postPatch = ''
    mkdir vendor
    tar -xzf ${libyalBundle} --strip-components=1 -C vendor
    for lib in libbfio libcdata libcerror libcfile libclocale libcnotify libcpath libcsplit libcthreads libfdatetime libfguid libuna; do
      cp -r "vendor/$lib" .
    done
    rm -rf vendor
  '';
  configureFlags = [ "--disable-python" "--disable-python2" "--disable-python3" "--disable-nls" ];
  env.NIX_CFLAGS_COMPILE = "-std=gnu17";
  enableParallelBuilding = true;
  postInstall = ''
    # Namespace the fork to prevent collisions with stock libvshadow CLI.
    for command in vshadowmount vshadowinfo vshadowdebug; do
      mv "$out/bin/$command" "$out/bin/$command-vss-carver"
    done
    wrapProgram "$out/bin/vshadowmount-vss-carver" --suffix PATH : "${pkgs.fuse3}/bin"
  '';
  meta = {
    description = "VSS mount tools for reconstructed vss_carver catalogs and stores";
    homepage = "https://github.com/mnrkbys/libvshadow-vss_carver";
    license = pkgs.lib.licenses.lgpl3Plus;
    mainProgram = "vshadowmount-vss-carver";
    platforms = [ "x86_64-linux" ];
  };
}
