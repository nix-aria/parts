{ lib, ... }: {
    imports = [ ./attrs.nix ];
    options.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
    };
    config._module.args.docsVisible = "shallow";
}
