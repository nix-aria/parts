{ lib, ... }: let
    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
    };
in {
    options.flake = {
        lib = lib.mkOption {
            type = lib.types.lazyAttrsOf lib.types.raw;
            default = { };
        };

        nixosModules = option;
        homeModules = option;
        flakeModules = option;
    };

    config.flake.lib.moduleOption = option;
}
