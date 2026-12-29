{ pkgs }:

let
  upstream = pkgs.chainsaw;
  data = pkgs.runCommand "chainsaw-${upstream.version}-rules" { } ''
    mkdir -p "$out/share/forenix/chainsaw"
    cp -r ${upstream.src}/rules ${upstream.src}/mappings "$out/share/forenix/chainsaw/"
    test -f "$out/share/forenix/chainsaw/mappings/sigma-event-logs-all.yml"
  '';
  rulePath = pkgs.writeShellApplication {
    name = "forenix-chainsaw-rules";
    text = ''
      printf '%s\n' ${data}/share/forenix/chainsaw
    '';
  };
  hunt = pkgs.writeShellApplication {
    name = "forenix-chainsaw-hunt";
    runtimeInputs = [ upstream ];
    text = ''
      exec chainsaw hunt --rule ${data}/share/forenix/chainsaw/rules "$@"
    '';
  };
in
pkgs.symlinkJoin {
  name = "forenix-chainsaw-${upstream.version}";
  paths = [ upstream data rulePath hunt ];
  inherit (upstream) version;
  meta = upstream.meta // { mainProgram = "chainsaw"; };
}
