{ lib, ... }: let
    inherit (lib) mkOption types;
in {
    flake.opts = {
        inherit mkOption types;

        any = args: mkOption ({
            type = types.lazyAttrsOf types.raw;
            default = {};
        } // args);

        modules = args: mkOption ({
            type = types.lazyAttrsOf types.deferredModule;
            default = {};
        } // args);
    };
}
