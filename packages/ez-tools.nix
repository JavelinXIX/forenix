{ pkgs, runtime }:

let
  inherit (pkgs) lib;
  sources = builtins.fromJSON (builtins.readFile ./ez-tools-lock.json);
  # SQLECmd copies evidence databases to a temporary directory before opening
  # them. The upstream default is next to its DLL, which is immutable in Nix.
  sqlLauncher = pkgs.writeShellScript "forenix-sqlecmd-launcher" ''
    set -euo pipefail
    dll="$1"
    shift
    for arg in "$@"; do
      case "$arg" in
        --temp|--temp=*|--help|-h|-\?|--version|--sync)
          exec ${runtime}/bin/dotnet "$dll" "$@"
          ;;
      esac
    done
    temp_dir=$(${pkgs.coreutils}/bin/mktemp -d)
    trap '${pkgs.coreutils}/bin/rm -rf -- "$temp_dir"' EXIT
    ${runtime}/bin/dotnet "$dll" "$@" --temp "$temp_dir"
  '';

  mkTool = tool: release: pkgs.stdenvNoCC.mkDerivation {
    pname = lib.toLower tool;
    inherit (release) version;
    src = pkgs.fetchurl {
      url = "https://download.ericzimmermanstools.com/net/${tool}.zip";
      sha256 = release.sha256;
    };

    nativeBuildInputs = [ pkgs.unzip pkgs.makeWrapper pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib pkgs.glibc ];
    dontUnpack = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin" "$out/libexec/ez-tools/${tool}"
      unzip -q "$src" -d "$out/libexec/ez-tools/${tool}"
      dll="$out/libexec/ez-tools/${tool}/${release.main}"
      test -f "$dll"
      test -f "''${dll%.dll}.runtimeconfig.json"
      makeWrapper ${if tool == "SQLECmd" then sqlLauncher else "${runtime}/bin/dotnet"} "$out/bin/${tool}" \
        --add-flags "$dll" \
        --set DOTNET_CLI_TELEMETRY_OPTOUT 1
      runHook postInstall
    '';

    meta = {
      description = "Eric Zimmerman .NET 10 command-line forensic tool: ${tool}";
      homepage = "https://tools.ericzimmermanstools.com/";
      mainProgram = tool;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };

  tools = lib.mapAttrs mkTool sources;
  # Resolve the original distribution directory, including read-only Maps,
  # BatchExamples and plugins where supplied by the upstream archive.
  pathHelper = pkgs.writeShellApplication {
    name = "forenix-ez-path";
    text = ''
      case "''${1:-}" in
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList (tool: release:
          "${tool}) printf '%s\\n' ${tools.${tool}}/libexec/ez-tools/${tool}/${builtins.dirOf release.main} ;;"
        ) sources)}
        *) echo "Usage: forenix-ez-path TOOL" >&2; exit 2 ;;
      esac
    '';
  };
in
pkgs.symlinkJoin {
  name = "forenix-ez-tools";
  paths = builtins.attrValues tools ++ [ pathHelper ];
  passthru = { inherit tools; };
  meta = {
    description = "Eric Zimmerman command-line forensic tools for .NET 10";
    homepage = "https://tools.ericzimmermanstools.com/";
    platforms = [ "x86_64-linux" ];
  };
}
