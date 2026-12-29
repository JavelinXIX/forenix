{ systems, catalog, mkPackages }:

{ config, lib, pkgs, ... }:

let
  cfg = config.programs.forenix;
  system = pkgs.stdenv.hostPlatform.system;
  supported = builtins.elem system systems;
  packages = mkPackages system;
in
{
  options.programs.forenix = {
    enable = lib.mkEnableOption "the Forenix Windows digital forensics environment";
    tools = lib.mapAttrs (_: description: {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        inherit description;
      };
    }) catalog;
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = supported;
      message = "Forenix currently supports x86_64-linux only.";
    }];

    home.packages = lib.optionals supported (
      lib.concatMap (name:
        lib.optional cfg.tools.${name}.enable packages.${name}
      ) (builtins.attrNames catalog)
    );
  };
}
