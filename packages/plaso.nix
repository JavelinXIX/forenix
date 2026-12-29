{ pkgs }:

let
  python = pkgs.python313;
  buildPython = python.withPackages (ps: [ ps.setuptools ps.wheel ]);
  pins = builtins.fromJSON (builtins.readFile ./plaso-lock.json);
  files = map (pin: pkgs.fetchurl {
    inherit (pin) url sha256;
    name = pin.filename;
  }) pins;
in
pkgs.stdenv.mkDerivation {
  pname = "plaso";
  version = "20261027";
  dontUnpack = true;
  nativeBuildInputs = [ pkgs.uv pkgs.makeWrapper pkgs.autoPatchelfHook buildPython ];
  buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib pkgs.bzip2 pkgs.openssl ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    export HOME="$TMPDIR/home"
    export UV_CACHE_DIR="$TMPDIR/uv-cache"
    export UV_PYTHON_DOWNLOADS=never
    mkdir -p "$HOME" wheels "$out"
    ${pkgs.lib.concatMapStringsSep "\n" (file: ''
      ln -s "${file}" "wheels/${file.name}"
    '') files}
    uv pip install --offline --no-deps --no-build-isolation \
      --python "${buildPython}/bin/python3" --prefix "$out" wheels/*
    # Only expose Plaso commands, not dependency-provided console scripts.
    mkdir -p "$out/libexec/plaso"
    for command in log2timeline psort pinfo psteal image_export; do
      test -x "$out/bin/$command"
      mv "$out/bin/$command" "$out/libexec/plaso/$command"
    done
    rm -rf "$out/bin"
    mkdir "$out/bin"
    for command in log2timeline psort pinfo psteal image_export; do
      makeWrapper "${python}/bin/python3" "$out/bin/$command" \
        --set PYTHONPATH "$out/${python.sitePackages}" --set PYTHONNOUSERSITE 1 \
        --add-flags "$out/libexec/plaso/$command"
      ln -s "$command" "$out/bin/$command.py"
    done
    runHook postInstall
  '';
  preFixup = ''
    addAutoPatchelfSearchPath "$out/${python.sitePackages}"
  '';
  meta = {
    description = "Plaso super-timeline extraction and processing";
    homepage = "https://github.com/log2timeline/plaso";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "log2timeline";
    platforms = [ "x86_64-linux" ];
  };
}
