{ lib, ... }: {
    options.flake.nixosModules = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
    };
}
