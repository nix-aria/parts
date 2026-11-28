{ lib, flake-parts-lib, ... }: flake-parts-lib.mkTransposedPerSystemModule {
    name = "bundlers";
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf (lib.types.functionTo lib.types.package);
        default = { };
    };
    file = ./bundlers.nix;
}
