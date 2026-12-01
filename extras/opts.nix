{ lib, ... }: {
    opts = let
        inherit (lib) mkOption types;
    in {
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
