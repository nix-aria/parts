{ lib, ... }: let
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
    };
in {
    options.flake = {
        lib = lib.mkOption {
            type = lib.types.types.lazyAttrsOf lib.types.raw;
            default = { };
        };

        osModules = option;
        nixosModules = option;
        homeModules = option;
    };
}
