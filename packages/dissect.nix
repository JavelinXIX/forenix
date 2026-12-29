{ pkgs }:

let
  # The pinned Nixpkgs declares dissect-target unsupported on Python >= 3.14.
  python = pkgs.python313;
  env = python.withPackages (ps:
    [ ps.dissect-target ps.python-registry ]
    ++ ps.dissect-target.optional-dependencies.full
  );
in
# Expose analysis commands and a namespaced interpreter, without replacing
# the user's own python, pip or other unversioned shell commands.
pkgs.runCommand "forenix-dissect-${python.pkgs.dissect-target.version}" {
  meta = {
    description = "Dissect with artefact plugins and the Forenix Python interpreter";
    homepage = "https://dissect.tools/";
    mainProgram = "target-query";
    platforms = [ "x86_64-linux" ];
  };
} ''
  mkdir -p "$out/bin"
  for tool in ${env}/bin/target-*; do
    test -x "$tool"
    ln -s "$tool" "$out/bin/$(basename "$tool")"
  done
  ln -s ${env}/bin/rdump "$out/bin/rdump"
  ln -s ${env}/bin/python3 "$out/bin/forenix-python"
  test -x "$out/bin/target-query"
  test -x "$out/bin/rdump"
  test -x "$out/bin/forenix-python"
''
