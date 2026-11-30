{
    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    outputs = inputs@{ nixpkgs, ... }:
    let
        lib = import ./lib.nix {
            inherit (nixpkgs) lib;
            inherit builtinModules;
        };

        builtinModules = {
            checks = ./modules/checks.nix;
            devShells = ./modules/devShells.nix;
            flake = ./modules/flake.nix;
            legacyPackages = ./modules/legacyPackages.nix;
            moduleWithSystem = ./modules/moduleWithSystem.nix;
            nixosConfigurations = ./modules/nixosConfigurations.nix;
            nixosModules = ./modules/nixosModules.nix;
            nixpkgs = ./modules/nixpkgs.nix;
            overlays = ./modules/overlays.nix;
            packages = ./modules/packages.nix;
            perSystem = ./modules/perSystem.nix;
            transposition = ./modules/transposition.nix;
            withSystem = ./modules/withSystem.nix;
        };

        extraModules = {
            easyOverlay = ./extras/easyOverlay.nix;
            flakeModules = ./extras/flakeModules.nix;
            modules = ./extras/modules.nix;
            bundlers = ./extras/bundlers.nix;
            touchup = ./extras/touchup.nix;
        };

        flakeModules = builtinModules // extraModules;
    in
    lib.mkFlake { inherit inputs; } {
        systems = [ ];
        flake = {
            inherit lib flakeModules;
            import = import ./import.nix;

            opts = let
                nlib = nixpkgs.lib;
            in {
                any = nlib.mkOption {
                    type = nlib.types.lazyAttrsOf nlib.types.raw;
                    default = nlib.mkDefault {};
                };

                modules = nlib.mkOption {
                    type = nlib.types.lazyAttrsOf nlib.types.deferredModule;
                    default = nlib.mkDefault {};
                };
            };

            modules.flake = flakeModules;
        };
    };
}
