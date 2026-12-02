{ config, lib, ... }: {
    options.touchup = lib.mkOption {
        type = lib.types.submoduleWith { modules = [ ./_touchup/attrs.nix ]; };
    };
    config.processedFlake = config.touchup.touchupApply config.flake;
}
