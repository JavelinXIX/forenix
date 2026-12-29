{ pkgs, tools }:

pkgs.runCommand "forenix-extra-forensics" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"

  # Prove ASCII and UTF-16LE extraction, not merely CLI startup.
  ${pkgs.python313}/bin/python3 - <<'PY'
from pathlib import Path
Path("fixture.bin").write_bytes(b"\x00\x00FORENIX_ASCII_MARKER\x00\x00" +
    "FORENIX_WIDE_MARKER".encode("utf-16le") + b"\x00\x00")
PY
  sha256sum fixture.bin > fixture.sha256
  ${tools.pstrings}/bin/pstrings -j 1 -m 8 -s fixture.bin > strings.txt
  grep -F FORENIX_ASCII_MARKER strings.txt
  grep -F FORENIX_WIDE_MARKER strings.txt
  sha256sum -c fixture.sha256
  ${tools.vss-carver}/bin/vss_carver --version
  ${tools.vss-carver}/bin/vss_catalog_sorter --help
  ${tools.vss-carver}/bin/vss_catalog_manipulator --help
  ${tools.linimagemounter}/bin/linimagemounter --help
  ${tools.linimagemounter}/bin/linimagemounter --version
  # Make sure both image format plugins are installed and loadable.
  ${tools.linimagemounter.xmount}/bin/xmount --info > xmount-info.txt
  grep -i 'ewf' xmount-info.txt
  grep -i 'raw' xmount-info.txt
  touch "$out"
''
