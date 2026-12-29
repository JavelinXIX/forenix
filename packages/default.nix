{ pkgs }:

let
  catalog = import ./catalog.nix;
  runtime = pkgs.dotnetCorePackages.runtime_10_0-bin;
  tools = {
    inherit (pkgs) regripper hivex volatility3 sleuthkit libewf yara duckdb jq uv;
    hayabusa = import ./hayabusa.nix { inherit pkgs; };
    chainsaw = import ./chainsaw.nix { inherit pkgs; };
    dissect = import ./dissect.nix { inherit pkgs; };
    dotnet-runtime = runtime;
    ez-tools = import ./ez-tools.nix { inherit pkgs runtime; };
    velociraptor = import ./velociraptor.nix { inherit pkgs; };
    pstrings = import ./pstrings.nix { inherit pkgs; };
    vss-carver = import ./vss-carver.nix { inherit pkgs; };
    linimagemounter = import ./linimagemounter.nix { inherit pkgs; };
  };
in
assert builtins.attrNames tools == builtins.attrNames catalog;
tools
