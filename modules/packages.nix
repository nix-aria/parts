{ lib, flake-parts-lib, ... }: flake-parts-lib.mkTransposedPerSystemModule {
    name = "packages";
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.package;
        default = { };
    };
    file = ./packages.nix;
}
