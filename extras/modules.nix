{ lib, moduleLocation, ... }: let
    inherit (lib.strings) escapeNixIdentifier;

    addInfo = class: moduleName:
    if class == "generic" then
        module: module
    else
        module: { ... }: {
            _class = class;
            _file = "${toString moduleLocation}#modules.${escapeNixIdentifier class}.${escapeNixIdentifier moduleName}";
            imports = [ module ];
        };
in {
    options.flake.modules = lib.mkOption {
        type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.deferredModule);
        apply = lib.mapAttrs (k: lib.mapAttrs (addInfo k));
    };
}
