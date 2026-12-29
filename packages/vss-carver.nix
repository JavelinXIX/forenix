{ pkgs }:

let
  python = pkgs.python313;
  rev = "3095e053c2d252dfab4788db9a8797bd4d23f8f3";
  fetchScript = name: sha256: pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/mnrkbys/vss_carver/${rev}/${name}";
    inherit sha256;
  };
  vss-carver = fetchScript "vss_carver.py" "41ac081f64e66b476081cd69926388f17d3d0d1ec7ebb85cbb0c8798134d4da7";
  vss-catalog-manipulator = fetchScript "vss_catalog_manipulator.py" "1390259904abf4c8b7ea20bf67dc13fef50e7b24d927dc7e8d8d7c5c05a7a213";
  vss-catalog-sorter = fetchScript "vss_catalog_sorter.py" "1b85820905f9c956a780a8b585f03c2fab8fbfd110d4802120ac21ccfd7afc2c";
  licenseFile = fetchScript "LICENSE" "e8a535d6fe90e627a40db93ed852cc1b625deffe78afedafdda674a5b0761500";

  # Official libyal manylinux wheels for CPython 3.13, pinned independently.
  mkBinding = { pname, version, url, sha256, module }:
    python.pkgs.buildPythonPackage {
      inherit pname version;
      format = "wheel";
      src = pkgs.fetchurl { inherit url sha256; };
      nativeBuildInputs = [ pkgs.autoPatchelfHook ];
      buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib pkgs.bzip2 pkgs.openssl ];
      doCheck = false;
      pythonImportsCheck = [ module ];
    };
  pyewf = mkBinding {
    pname = "libewf-python";
    version = "20260924";
    url = "https://files.pythonhosted.org/packages/1c/16/fcc28fb9d958bc6312fc0422ddc8ca3bc584b843472e071339480cb63b7c/libewf_python-20260924-cp313-cp313-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
    sha256 = "0798b96710656ed1c84727d5ab9caf61c8bdf62c2fa69747503ee1c9e07e7563";
    module = "pyewf";
  };
  pyvmdk = mkBinding {
    pname = "libvmdk-python";
    version = "20260714";
    url = "https://files.pythonhosted.org/packages/6f/6b/00e311b7dddfcaec620ba61f723a9f29fe385c8dc8b285307d948241ce5a/libvmdk_python-20260714-cp313-cp313-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
    sha256 = "9f6b476fa265cdbd361661a7a2a47a72b7aba4a00b051790782ef5310fd1d03e";
    module = "pyvmdk";
  };
  # Both wheels ship a top-level _build.py helper which collides in
  # python.withPackages. Keep the two site-packages trees separate.
  modulePath = "${pyewf}/${python.sitePackages}:${pyvmdk}/${python.sitePackages}";
in
pkgs.runCommand "vss-carver-20200312" {
  nativeBuildInputs = [ pkgs.makeWrapper ];
  meta = {
    description = "Carve and rebuild Volume Shadow Snapshot catalogs and stores";
    homepage = "https://github.com/mnrkbys/vss_carver";
    license = pkgs.lib.licenses.mit;
    mainProgram = "vss_carver";
    platforms = [ "x86_64-linux" ];
  };
} ''
  mkdir -p "$out/bin" "$out/share/vss-carver"
  install -m644 ${licenseFile} "$out/share/vss-carver/LICENSE"
  install -m644 ${vss-carver} "$out/share/vss-carver/vss_carver.py"
  install -m644 ${vss-catalog-manipulator} "$out/share/vss-carver/vss_catalog_manipulator.py"
  install -m644 ${vss-catalog-sorter} "$out/share/vss-carver/vss_catalog_sorter.py"
  for tool in vss_carver vss_catalog_manipulator vss_catalog_sorter; do
    makeWrapper ${python}/bin/python3 "$out/bin/$tool" \
      --set PYTHONPATH "${modulePath}" --set PYTHONNOUSERSITE 1 \
      --add-flags "$out/share/vss-carver/$tool.py"
    ln -s "$tool" "$out/bin/$tool.py"
  done
''
