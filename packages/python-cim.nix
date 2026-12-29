{ pkgs }:
let
  python = pkgs.python313;
  vstruct = python.pkgs.buildPythonPackage {
    pname = "vivisect-vstruct-wb";
    version = "1.0.3";
    pyproject = true;
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/68/cb/9a2c1e760298efeb00e2e87a6ebcba557a46a3c6aad1df1d4e7c1d6a6c8d/vivisect-vstruct-wb-1.0.3.tar.gz";
      sha256 = "0119b2b1a8626072dfc62c6f8ae2120bfd7d592f2581f18dfa0d7f0afb41314f";
    };
    build-system = [ python.pkgs.setuptools ];
    doCheck = false;
    pythonImportsCheck = [ "vstruct" ];
  };
  env = python.withPackages (ps: [ vstruct ps.funcy ps.hexdump ps.intervaltree ]);
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "python-cim";
  version = "1.1-20180723";
  src = pkgs.fetchurl {
    url = "https://codeload.github.com/mandiant/flare-wmi/tar.gz/b0a5a094ff9ca7d7a1c4fc711dc00c74dec4b6b1";
    name = "flare-wmi-b0a5a09.tar.gz";
    sha256 = "429e9c8353a29bce14dff5f2fa8e62cbf97fd19e9527aab415848d400fe9e0d3";
  };
  nativeBuildInputs = [ pkgs.makeWrapper ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/python-cim" "$out/bin"
    cp -r python-cim/cim "$out/share/python-cim/"
    cp -r python-cim/samples "$out/share/python-cim/"
    install -m644 LICENSE.txt "$out/share/python-cim/LICENSE.txt"
    # Keep the offline parsing API and non-GUI examples; omit the old Qt UI.
    makeWrapper ${env}/bin/python3 "$out/bin/cim-python" \
      --set PYTHONPATH "$out/share/python-cim" --set PYTHONNOUSERSITE 1
    for command in timeline show_filtertoconsumerbindings show_CCM_RecentlyUsedApps dump_class_definition dump_class_instance; do
      makeWrapper ${env}/bin/python3 "$out/bin/cim-$command" \
        --set PYTHONPATH "$out/share/python-cim" --set PYTHONNOUSERSITE 1 \
        --add-flags "$out/share/python-cim/samples/$command.py"
    done
    runHook postInstall
  '';
  meta = {
    description = "Offline Windows WMI repository parser and analysis API";
    homepage = "https://github.com/mandiant/flare-wmi";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "cim-timeline";
    platforms = [ "x86_64-linux" ];
  };
}
