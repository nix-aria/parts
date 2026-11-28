{ config, lib, ... }: {
    options.touchup = lib.mkOption {
        type = lib.types.submoduleWith { modules = [ ./touchup/attrs.nix ]; };
    };
    config.processedFlake = config.touchup.touchupApply config.flake;
}
