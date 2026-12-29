{ pkgs, tools }:

pkgs.runCommand "forenix-tools-integration" {
  nativeBuildInputs = [ pkgs.ntfs3g ];
} ''
  export HOME="$TMPDIR/home"
  export XDG_CACHE_HOME="$HOME/.cache"
  export XDG_DATA_HOME="$HOME/.local/share"
  export XDG_CONFIG_HOME="$HOME/.config"
  mkdir -p "$HOME"

  ${tools.hayabusa}/bin/hayabusa list-profiles
  ${tools.chainsaw}/bin/chainsaw --version
  ${tools.chainsaw}/bin/chainsaw analyse --help
  rules=$(${tools.chainsaw}/bin/forenix-chainsaw-rules)
  test -d "$rules/rules"
  test -f "$rules/mappings/sigma-event-logs-all.yml"
  ${tools.chainsaw}/bin/forenix-chainsaw-hunt --help

  ${tools.regripper}/bin/regripper -l -c > regripper-plugins.csv
  grep -F 'Plugin,Version,Hive,Description' regripper-plugins.csv
  grep -i amcache regripper-plugins.csv
  test -x ${tools.hivex}/bin/hivexget
  ${tools.volatility3}/bin/vol --help
  test -x ${tools.volatility3}/bin/volshell
  test -x ${tools.libewf}/bin/ewfinfo
  test -x ${tools.libewf}/bin/ewfexport

  # Generate a clean NTFS image and inspect it without mounting or modifying it.
  export PATH="${pkgs.ntfs3g}/bin:${pkgs.ntfs3g}/sbin:$PATH"
  truncate -s 64M fixture.img
  mkntfs -F -Q fixture.img
  sha256sum fixture.img > before.sha256
  ${tools.sleuthkit}/bin/fsstat -f ntfs fixture.img > fsstat.txt
  grep -i 'NTFS' fsstat.txt
  ${tools.sleuthkit}/bin/fls -f ntfs fixture.img > fls.txt
  grep -F '$MFT' fls.txt
  sha256sum -c before.sha256

  printf '%s\n' 'FORENIX_BENIGN_FIXTURE' > sample.txt
  cat > sample.yar <<'EOF'
rule ForenixSmokeTest {
    strings:
        $marker = "FORENIX_BENIGN_FIXTURE"
    condition:
        $marker
}
EOF
  ${tools.yara}/bin/yara sample.yar sample.txt | grep -F 'ForenixSmokeTest sample.txt'
  ${tools.duckdb}/bin/duckdb -csv -noheader -c 'SELECT 42;' | grep -x 42
  printf '%s\n' '{"EventID": 4688}' | ${tools.jq}/bin/jq -e '.EventID == 4688'
  ${tools.uv}/bin/uv --version
  ${tools.uv}/bin/uvx --version

  touch "$out"
''
