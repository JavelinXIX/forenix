{ pkgs, tools }:

let
  names = builtins.attrNames (builtins.fromJSON (builtins.readFile ../packages/ez-tools-lock.json));
in
pkgs.runCommand "forenix-ez-tools-integration" {
  nativeBuildInputs = [ pkgs.ntfs3g pkgs.python3 ];
} ''
  export HOME="$TMPDIR/home"
  export XDG_CACHE_HOME="$HOME/.cache"
  export XDG_DATA_HOME="$HOME/.local/share"
  export DOTNET_CLI_HOME="$HOME"
  export DOTNET_CLI_TELEMETRY_OPTOUT=1
  export TERM=dumb
  mkdir -p "$HOME"

  ${tools.dotnet-runtime}/bin/dotnet --list-runtimes | grep -E 'Microsoft.NETCore.App 10\.'
  for tool in ${pkgs.lib.escapeShellArgs names}; do
    echo "Checking $tool"
    ${tools.ez-tools}/bin/forenix-ez-path "$tool" | while IFS= read -r path; do test -d "$path"; done
    "${tools.ez-tools}/bin/$tool" --help > "$tool.help" 2>&1 || { cat "$tool.help"; exit 1; }
    test -s "$tool.help"
  done

  # Real MFTECmd parse of a clean, generated NTFS volume's $MFT.
  export PATH="${pkgs.ntfs3g}/bin:${pkgs.ntfs3g}/sbin:$PATH"
  truncate -s 64M fixture.img
  mkntfs -F -Q fixture.img
  ${tools.sleuthkit}/bin/icat -f ntfs fixture.img 0 > '$MFT'
  sha256sum '$MFT' > before.sha256
  mkdir -p "$TMPDIR/mft-result"
  ${tools.ez-tools}/bin/MFTECmd -f "$PWD/\$MFT" --csv "$TMPDIR/mft-result" --csvf mft.csv
  test -s "$TMPDIR/mft-result/mft.csv"
  grep -F '$MFT' "$TMPDIR/mft-result/mft.csv"
  sha256sum -c before.sha256

  # Exercise the Linux SQLite.Interop native library, file copying,
  # map execution, CSV export and automatic writable temporary directory.
  mkdir -p "$TMPDIR/maps" "$TMPDIR/sql-result"
  python3 - <<'PY'
import sqlite3
with sqlite3.connect("fixture.db") as db:
    db.execute("CREATE TABLE forenix_events (name TEXT)")
    db.execute("INSERT INTO forenix_events VALUES ('FORENIX_SQLITE_FIXTURE')")
PY
  cat > "$TMPDIR/maps/Forenix_Test.smap" <<'EOF'
Description: Forenix synthetic SQLite test
Author: Forenix
Email: test@example.invalid
Id: dfe5d585-a24b-499e-ad1d-12df107e3e0b
Version: 1.0
CSVPrefix: Forenix
FileName: fixture.db
IdentifyQuery: SELECT count(*) FROM sqlite_master WHERE type='table' AND name='forenix_events';
IdentifyValue: 1
Queries:
    -
        Name: Forenix Events
        Query: |
                SELECT name FROM forenix_events;
        BaseFileName: Events
EOF
  sha256sum fixture.db > sqlite.sha256
  ${tools.ez-tools}/bin/SQLECmd -f "$PWD/fixture.db" --maps "$TMPDIR/maps" --csv "$TMPDIR/sql-result"
  grep -F 'FORENIX_SQLITE_FIXTURE' "$TMPDIR/sql-result/"*.csv
  sha256sum -c sqlite.sha256

  touch "$out"
''
