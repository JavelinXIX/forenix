{ pkgs }:

let
  rev = "c057fffe8a13682eb2c847ecb9bcf9793a616d67";
  src = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/mnrkbys/linimagemounter/${rev}/linimagemounter.py";
    sha256 = "72eb1ff37590502f50df8987fb5c20c36a9209832aa7a443710f305f357b7b80";
  };
  licenseFile = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/mnrkbys/linimagemounter/${rev}/LICENSE";
    sha256 = "c6fe047570405d0bb50798367b00a2c468c44089c0e334d387826dcaa260144f";
  };
  xmount = import ./xmount.nix { inherit pkgs; };
  deps = with pkgs; [ xmount multipath-tools util-linux lvm2 btrfs-progs fuse3 which ];
  toolPath = pkgs.lib.makeBinPath deps + ":" + pkgs.lib.makeSearchPathOutput "bin" "sbin" deps;
in
pkgs.runCommand "linimagemounter-20250623" {
  nativeBuildInputs = [ pkgs.makeWrapper ];
  passthru = { inherit xmount; };
  meta = {
    description = "Mount Linux forensic DD/E01 images with an xmount overlay";
    homepage = "https://github.com/mnrkbys/linimagemounter";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "linimagemounter";
    platforms = [ "x86_64-linux" ];
  };
} ''
  mkdir -p "$out/bin" "$out/share/linimagemounter"
  install -m644 ${src} "$out/share/linimagemounter/linimagemounter.py"
  install -m644 ${licenseFile} "$out/share/linimagemounter/LICENSE"
  # Upstream uses the FUSE 2 helper name. xmount 1.3.1 uses FUSE 3.
  substituteInPlace "$out/share/linimagemounter/linimagemounter.py" \
    --replace-fail '"FUSERMOUNT": "fusermount"' '"FUSERMOUNT": "fusermount3"'
  makeWrapper ${pkgs.python313}/bin/python3 "$out/bin/linimagemounter" \
    --add-flags "$out/share/linimagemounter/linimagemounter.py" \
    --prefix PATH : "${toolPath}"
  ln -s linimagemounter "$out/bin/linimagemounter.py"
''
