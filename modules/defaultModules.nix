{ lib, ... }: let
    raw-option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
    };

    option = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
    };
in {
    options.flake = {
        lib = raw-option;
        types = raw-option;

        nixosModules = option;
        homeModules = option;
        flakeModules = option;
    };

    config.flake.lib.moduleOption = option;
}
