{ pkgs }:

let
  catalog = import ./catalog.nix;
  tools = {
    inherit (pkgs) regripper hivex volatility3 sleuthkit libewf yara duckdb jq uv;
    hayabusa = import ./hayabusa.nix { inherit pkgs; };
    chainsaw = import ./chainsaw.nix { inherit pkgs; };
    dissect = import ./dissect.nix { inherit pkgs; };
  };
in
assert builtins.attrNames tools == builtins.attrNames catalog;
tools
