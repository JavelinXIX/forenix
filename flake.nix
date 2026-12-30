{
  description = "Forenix: declarative Windows digital forensics environment for Home Manager";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/a70507a5bf7d2cf17e49402ec3da4471a4d2867d";

  outputs = { self, nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forSystems = nixpkgs.lib.genAttrs systems;
      catalog = import ./packages/catalog.nix;
      # Allow only the explicitly selected non-free packages, not other unfree software.
      mkPkgs = system: import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [ "volatility3" "vscode" ];
      };
      mkPackages = system: import ./packages { pkgs = mkPkgs system; };
    in {
      packages = forSystems (system:
        let
          pkgs = mkPkgs system;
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
          pkgs = mkPkgs system;
          tools = mkPackages system;
        in {
          integration = import ./checks/integration.nix { inherit pkgs tools; };
          dissect = import ./checks/dissect.nix { inherit pkgs tools; };
          ez-tools = import ./checks/ez-tools.nix { inherit pkgs tools; };
          velociraptor = import ./checks/velociraptor.nix { inherit pkgs tools; };
          extra-forensics = import ./checks/extra-forensics.nix { inherit pkgs tools; };
          forensic-expansion = import ./checks/forensic-expansion.nix { inherit pkgs tools; };
          plaso = import ./checks/plaso.nix { inherit pkgs tools; };
          editors = import ./checks/editors.nix { inherit pkgs tools; };
          bundle = self.packages.${system}.default;
        }
      );

      formatter = forSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
