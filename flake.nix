{
    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    outputs = inputs@{ nixpkgs, ... }:
    let
        importlib = import ./import.nix;

        lib = import ./lib.nix {
            inherit (nixpkgs) lib;
            inherit builtinModules;
        };

        builtinModules = importlib.set ./modules;
        extraModules = importlib.set ./extras;
        flakeModules = builtinModules // extraModules;
    in
    lib.mkFlake { inherit inputs; } {
        systems = [ ];
        flake = {
            inherit lib flakeModules;
            modules.flake = flakeModules;
            import = importlib;
        };
    };
}
