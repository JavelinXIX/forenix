{ pkgs, tools }:

pkgs.runCommand "forenix-velociraptor-integration" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"

  ${tools.velociraptor}/bin/velociraptor version | grep -F '0.77.6'
  ${tools.velociraptor}/bin/velociraptor artifacts list 'Windows.System.AuditPolicy' | grep -F 'Windows.System.AuditPolicy'
  ${tools.velociraptor}/bin/velociraptor query 'SELECT 42 AS marker FROM scope()' --format jsonl --output result.jsonl
  ${tools.jq}/bin/jq -e '.marker == 42' result.jsonl
  touch "$out"
''
