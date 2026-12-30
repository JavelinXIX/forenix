{ systems, packages }:

{ config, lib, pkgs, ... }:

let
  cfg = config.programs.forenix;
  system = pkgs.stdenv.hostPlatform.system;
  supported = builtins.elem system systems;
in
{
  options.programs.forenix = {
    enable = lib.mkEnableOption "the Forenix digital forensics toolkit";
    profile = lib.mkOption {
      type = lib.types.enum [ "cli" "full" ];
      default = "full";
      description = "Install the CLI or full desktop toolkit system-wide. No services, capabilities, or desktop settings are changed.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = supported;
      message = "forenix supports x86_64-linux only.";
    }];
    environment.systemPackages = lib.optionals supported [ packages.${system}.${cfg.profile} ];
  };
}
