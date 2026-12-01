{ lib, ... }: {
    flake.opts = {
        inherit (lib) mkOption mkOptionType mkOptionDefault;

        mkOptionFunc = default_args: args: lib.mkOption (default_args // args);
        mkOptionsModule = options: ({...}: { inherit options; });
    } // lib.filterAttrs (_: lib.types.isOptionType) lib.types;
}
