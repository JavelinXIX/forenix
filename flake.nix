{
  description = "Forenix: declarative Windows digital forensics environment for Home Manager";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/a70507a5bf7d2cf17e49402ec3da4471a4d2867d";

  outputs = { self, nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forSystems = nixpkgs.lib.genAttrs systems;
      catalog = import ./packages/catalog.nix;
      mkPackages = system: import ./packages {
        pkgs = nixpkgs.legacyPackages.${system};
      };
    in {
      packages = forSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tools = mkPackages system;
        in tools // {
          default = pkgs.buildEnv {
            name = "forenix";
            paths = builtins.attrValues tools;
            pathsToLink = [ "/bin" "/share/forenix" ];
          };
        }
      );

      homeManagerModules.default = import ./modules/home-manager.nix {
        inherit systems catalog mkPackages;
      };

      checks = forSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tools = mkPackages system;
        in {
          integration = import ./checks/integration.nix { inherit pkgs tools; };
          dissect = import ./checks/dissect.nix { inherit pkgs tools; };
          bundle = self.packages.${system}.default;
        }
      );

      formatter = forSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
