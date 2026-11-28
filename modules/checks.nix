{ lib, flake-parts-lib, ... }: flake-parts-lib.mkTransposedPerSystemModule {
    name = "checks";
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.package;
        default = { };
    };
    file = ./checks.nix;
}
