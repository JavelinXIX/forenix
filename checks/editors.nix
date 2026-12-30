{ pkgs, tools }:

pkgs.runCommand "forenix-editors-integration" { nativeBuildInputs = [ pkgs.python313 pkgs.bash pkgs.which ]; } ''
  export HOME="$TMPDIR/home"
  export XDG_CONFIG_HOME="$HOME/.config"
  export XDG_DATA_HOME="$HOME/.local/share"
  export XDG_CACHE_HOME="$HOME/.cache"
  mkdir -p "$HOME"

  test -x ${tools.vscode}/bin/code
  # The upstream launcher uses /usr/bin/env, which NixOS provides but a
  # pure build sandbox does not. Execute the wrapped launcher via Bash.
  bash ${tools.vscode}/bin/.code-wrapped --version
  test -x ${tools.imhex}/bin/imhex
  test -d ${tools.imhex}/share
  test -x ${tools.trivium}/bin/trivium
  test -x ${tools.trivium}/bin/trivium-desktop
  test -f ${tools.trivium}/share/applications/Trivium.desktop
  test -f ${tools.trivium}/share/icons/hicolor/512x512/apps/trivium-desktop.png
  test -f ${tools.trivium}/share/licenses/trivium-cli/LICENSE

  python3 - <<'PY'
import csv
import hashlib
import json
from pathlib import Path
import subprocess

root = Path.cwd()
source = root / "events.csv"
source.write_text("EventID,Message\n4624,Success\n4625,Failed login\n", encoding="utf-8")
digest = hashlib.sha256(source.read_bytes()).hexdigest()
with subprocess.Popen(
    ["${tools.trivium}/bin/trivium-cli", "--workspace", str(root / "workspace")],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True,
) as proc:
    def call(i, method, params):
        proc.stdin.write(json.dumps(dict(version="0.8.0", id=i, method=method, params=params)) + "\n")
        proc.stdin.flush()
        reply = json.loads(proc.stdout.readline())
        assert reply["id"] == i and reply["ok"], reply
        return reply["result"]

    assert call(1, "hello", {})["engineVersion"] == "0.8.0"
    meta = call(2, "import", {
        "path": str(source), "delimiter": ",",
        "importOptions": {"encoding": "auto", "hasHeaders": True, "recover": False},
    })["meta"]
    assert meta["total_records"] == 2 and meta["source_sha256"] == digest
    query = call(3, "query", {
        "projectId": meta["id"], "search": '"Failed login"', "limit": 20,
    })
    assert query["total_filtered_rows"] == 1
    assert query["rows"][0]["cells"]["c000001"]["text"] == "4625"
    dest = root / "filtered.csv"
    result = call(4, "export", {
        "projectId": meta["id"], "search": '"Failed login"', "scope": "filtered",
        "destination": str(dest), "includeAnnotations": False,
    })
    assert result["rows"] == 1
    with dest.open(newline="", encoding="utf-8") as stream:
        assert list(csv.DictReader(stream)) == [{"EventID": "4625", "Message": "Failed login"}]
    proc.stdin.close()
    assert proc.wait(timeout=30) == 0
assert hashlib.sha256(source.read_bytes()).hexdigest() == digest
PY
  touch "$out"
''
