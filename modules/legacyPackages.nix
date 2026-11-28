{ lib, flake-parts-lib, ... }: flake-parts-lib.mkTransposedPerSystemModule {
    name = "legacyPackages";
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
    };
    file = ./legacyPackages.nix;
}
