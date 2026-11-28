{ lib, flake-parts-lib, ... }: flake-parts-lib.mkTransposedPerSystemModule {
    name = "devShells";
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.package;
        default = { };
    };
    file = ./devShells.nix;
}
