{ systems, catalog, mkPackages }:

{ config, lib, pkgs, ... }:

let
  cfg = config.programs.forenix;
  system = pkgs.stdenv.hostPlatform.system;
  supported = builtins.elem system systems;
  packages = mkPackages system;
  applyWallpaper = pkgs.writeShellApplication {
    name = "forenix-xfce-wallpaper";
    runtimeInputs = [ pkgs.xfce.xfconf pkgs.xorg.xrandr pkgs.gawk pkgs.coreutils ];
    text = builtins.readFile ../scripts/xfce-wallpaper.sh;
  };
in
{
  options.programs.forenix = {
    enable = lib.mkEnableOption "the Forenix Windows digital forensics environment";
    wallpaper = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Install the Forenix wallpaper.";
      };
      xfce.enable = lib.mkEnableOption "applying the Forenix wallpaper at Xfce login";
    };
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

    xdg.dataFile."forenix/wallpaper.png" = lib.mkIf cfg.wallpaper.enable {
      source = ../assets/wallpaper.png;
    };

    xdg.configFile."autostart/forenix-wallpaper.desktop" =
      lib.mkIf (cfg.wallpaper.enable && cfg.wallpaper.xfce.enable) {
        text = ''
          [Desktop Entry]
          Type=Application
          Name=Forenix Wallpaper
          Exec=${applyWallpaper}/bin/forenix-xfce-wallpaper ${../assets/wallpaper.png}
          OnlyShowIn=XFCE;
          Terminal=false
        '';
      };

    home.packages = lib.optionals supported (
      lib.concatMap (name:
        lib.optional cfg.tools.${name}.enable packages.${name}
      ) (builtins.attrNames catalog)
    );
  };
}
