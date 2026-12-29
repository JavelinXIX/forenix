{ pkgs, tools }:

pkgs.runCommand "forenix-dissect-integration" { } ''
  export HOME="$TMPDIR/home"
  export XDG_CACHE_HOME="$HOME/.cache"
  export XDG_DATA_HOME="$HOME/.local/share"
  mkdir -p "$HOME"

  ${tools.dissect}/bin/target-query --help
  ${tools.dissect}/bin/target-info --help
  ${tools.dissect}/bin/rdump --help
  ${tools.dissect}/bin/forenix-python - <<'PY'
from dissect.target import Target
from dissect import ntfs, regf, eventlog, shellitem, esedb
from Registry import Registry
from flow.record import RecordDescriptor

# Exercise the record API used when writing custom artefact parsers.
record = RecordDescriptor("forenix/test", [("string", "name")])(
    name="benign-fixture"
)
assert record.name == "benign-fixture"
assert Target is not None
PY
  touch "$out"
''
