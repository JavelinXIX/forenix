{ pkgs }:
let
  python = pkgs.python313;
  src = pkgs.fetchurl {
    url = "https://codeload.github.com/msuhanov/yarp/tar.gz/125729d78cc1a72cda47e8e5d8ead260ee46a46c";
    name = "yarp-1.0.33.tar.gz";
    sha256 = "f89e8c2025c8e3b27bbf4c4c62c2a8223225592af130393b130b856e6f12729f";
  };
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "forensic-yarp";
  version = "1.0.33";
  inherit src;
  nativeBuildInputs = [ pkgs.makeWrapper ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/yarp" "$out/bin"
    cp -r yarp "$out/share/yarp/"
    install -m644 License "$out/share/yarp/LICENSE"
    # The optional llfuse-based mount command needs the retired FUSE 2 ABI.
    for command in yarp-carver yarp-memcarver yarp-print yarp-timeline; do
      install -m644 "$command" "$out/share/yarp/$command"
      makeWrapper ${python}/bin/python3 "$out/bin/$command" \
        --set PYTHONPATH "$out/share/yarp" --set PYTHONNOUSERSITE 1 \
        --add-flags "$out/share/yarp/$command"
    done
    makeWrapper ${python}/bin/python3 "$out/bin/yarp-python" \
      --set PYTHONPATH "$out/share/yarp" --set PYTHONNOUSERSITE 1
    runHook postInstall
  '';
  meta = {
    description = "Maxim Suhanov's Windows registry parser and carver (not the robotics package)";
    homepage = "https://github.com/msuhanov/yarp";
    license = pkgs.lib.licenses.gpl3Only;
    mainProgram = "yarp-print";
    platforms = [ "x86_64-linux" ];
  };
}
