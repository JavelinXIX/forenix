{ pkgs }:
let
  python = pkgs.python313;
  pythonEvtx = python.pkgs.buildPythonPackage {
    pname = "python-evtx";
    version = "0.8.1";
    format = "wheel";
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/32/12/f16a7a2f118a07649633b8f72803b932c8d9f0d24a2822cc08a1879ddf6f/python_evtx-0.8.1-py3-none-any.whl";
      sha256 = "46336b854dbe0a1e75873ae30db5f583c9d2262ff1d21bdb6b1e624ecfa18ddb";
    };
    dependencies = [ python.pkgs.hexdump ];
    doCheck = false;
    pythonImportsCheck = [ "Evtx.Evtx" ];
  };
  env = python.withPackages (ps: [ pythonEvtx ps.six ps.lxml ]);
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "evtxtract";
  version = "0.2.4";
  src = pkgs.fetchurl {
    url = "https://codeload.github.com/williballenthin/EVTXtract/tar.gz/0895be4c25125b5d087cc1c51b601e2852a67b85";
    name = "evtxtract-0.2.4.tar.gz";
    sha256 = "58c46885941857a97a7c6ff2548262a152ce622a1616cd8e8411725628da44f8";
  };
  nativeBuildInputs = [ pkgs.makeWrapper ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/evtxtract" "$out/bin"
    cp -r evtxtract "$out/share/evtxtract/"
    install -m644 LICENSE.TXT "$out/share/evtxtract/LICENSE"
    # Invoke the upstream console entry point, preserving its exit status.
    cat > "$out/share/evtxtract/main.py" <<'PY'
from evtxtract.main import main
raise SystemExit(main())
PY
    makeWrapper ${env}/bin/python3 "$out/bin/evtxtract" \
      --set PYTHONNOUSERSITE 1 --add-flags "$out/share/evtxtract/main.py"
    runHook postInstall
  '';
  meta = {
    description = "Recover EVTX records from raw binary data";
    homepage = "https://github.com/williballenthin/EVTXtract";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "evtxtract";
    platforms = [ "x86_64-linux" ];
  };
}
