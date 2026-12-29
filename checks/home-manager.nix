# CI-only evaluation against a real, pinned Home Manager revision.
let
  forenix = builtins.getFlake (toString ../.);
  hm = builtins.getFlake "github:nix-community/home-manager/9119e111003c5f7bacaf5c51e554f93d8c32f1f1";
  pkgs = forenix.inputs.nixpkgs.legacyPackages.x86_64-linux;
  catalog = import ../packages/catalog.nix;
  names = builtins.attrNames catalog;
  mkConfig = extra: hm.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      forenix.homeManagerModules.default
      {
        home.username = "test";
        home.homeDirectory = "/home/test";
        home.stateVersion = "26.11";
      }
      extra
    ];
  };
  enabled = mkConfig { programs.forenix.enable = true; };
  disabled = mkConfig { };
  selective = mkConfig {
    programs.forenix = {
      enable = true;
      tools = pkgs.lib.genAttrs names (name: { enable = name == "hayabusa"; });
    };
  };
  xfceWallpaper = mkConfig {
    programs.forenix = {
      enable = true;
      wallpaper.xfce.enable = true;
    };
  };
  noWallpaper = mkConfig {
    programs.forenix = {
      enable = true;
      wallpaper.enable = false;
      wallpaper.xfce.enable = true;
    };
  };
  hasWallpaper = configuration: builtins.hasAttr "forenix/wallpaper.png" configuration.config.xdg.dataFile;
  autoWallpaper = configuration: builtins.hasAttr "autostart/forenix-wallpaper.desktop" configuration.config.xdg.configFile;
  hasTool = configuration: name: builtins.any
    (p: (p.outPath or null) == forenix.packages.x86_64-linux.${name}.outPath)
    configuration.config.home.packages;
in
assert builtins.all (hasTool enabled) names;
assert hasWallpaper enabled;
assert !(autoWallpaper enabled);
assert !(hasWallpaper disabled);
assert !(autoWallpaper disabled);
assert hasWallpaper xfceWallpaper;
assert autoWallpaper xfceWallpaper;
assert !(hasWallpaper noWallpaper);
assert !(autoWallpaper noWallpaper);
assert !(builtins.any (hasTool disabled) names);
assert hasTool selective "hayabusa";
assert !(builtins.any (hasTool selective) (builtins.filter (n: n != "hayabusa") names));
{
  enabled = enabled.activationPackage.drvPath;
  disabled = disabled.activationPackage.drvPath;
  selective = selective.activationPackage.drvPath;
  xfceWallpaper = xfceWallpaper.activationPackage.drvPath;
  noWallpaper = noWallpaper.activationPackage.drvPath;
}
