{ pkgs, full, cli }:

pkgs.runCommand "forenix-profile-integration" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"
  for command in hayabusa chainsaw vol MFTECmd log2timeline memprocfs yara tshark trivium-cli; do
    test -x ${cli}/bin/"$command"
    test -x ${full}/bin/"$command"
  done
  for command in code imhex trivium trivium-desktop wireshark; do
    test -x ${full}/bin/"$command"
    test ! -e ${cli}/bin/"$command"
  done
  test -f ${full}/share/forenix/wallpaper.png
  test -f ${full}/share/applications/Trivium.desktop
  test -f ${full}/share/icons/hicolor/512x512/apps/trivium-desktop.png
  ${cli}/bin/tshark --version
  ${cli}/bin/yara --version
  printf '%s\n' '{"version":"0.8.0","id":1,"method":"hello","params":{}}' \
    | ${cli}/bin/trivium-cli --workspace "$TMPDIR/workspace" \
    | ${pkgs.jq}/bin/jq -e '.ok == true and .result.engineVersion == "0.8.0"'
  touch "$out"
''
