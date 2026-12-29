{ pkgs, tools }:
pkgs.runCommand "forenix-plaso-integration" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"
  ${tools.plaso}/bin/log2timeline --version
  ${tools.plaso}/bin/psort --version
  ${tools.plaso}/bin/pinfo --version
  ${tools.plaso}/bin/log2timeline --parsers list > parsers.txt
  grep -F 'bodyfile' parsers.txt
  grep -F 'winevtx' parsers.txt
  printf '%s\n' '0|/FORENIX_MARKER|1|r/rrw-r--r--|0|0|4|1700000000|1700000001|1700000002|1700000003' > body.txt
  sha256sum body.txt > body.sha256
  ${tools.plaso}/bin/log2timeline --storage-file timeline.plaso \
    --parsers bodyfile --single-process --status-view none body.txt
  ${tools.plaso}/bin/psort -o dynamic -w timeline.csv --status-view none timeline.plaso
  test "$(grep -c FORENIX_MARKER timeline.csv)" -eq 4
  sha256sum -c body.sha256
  touch "$out"
''
