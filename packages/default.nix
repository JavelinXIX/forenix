{ pkgs }:

let
  catalog = import ./catalog.nix;
  runtime = pkgs.dotnetCorePackages.runtime_10_0-bin;
  tools = {
    inherit (pkgs) regripper hivex volatility3 sleuthkit libewf yara duckdb jq uv;
    inherit (pkgs) bmc-tools testdisk libbde hashdeep ripgrep wireshark vscode imhex;
    trivium = import ./trivium.nix { inherit pkgs; };
    bulk-extractor = pkgs.bulk_extractor;
    sqlite = pkgs.sqlite-interactive;
    memprocfs = import ./memprocfs.nix { inherit pkgs; };
    plaso = import ./plaso.nix { inherit pkgs; };
    yarp = import ./yarp.nix { inherit pkgs; };
    evtxtract = import ./evtxtract.nix { inherit pkgs; };
    libvshadow-vss-carver = import ./libvshadow-vss-carver.nix { inherit pkgs; };
    python-cim = import ./python-cim.nix { inherit pkgs; };
    libesedb = import ./libesedb.nix { inherit pkgs; };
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
