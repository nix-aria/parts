{ lib, flake-parts-lib, moduleLocation, ... }: let
    flakeModulesOption = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
        apply = lib.mapAttrs (k: v: {
            _file = "${toString moduleLocation}#flakeModules.${k}";
            key = "${toString moduleLocation}#flakeModules.${k}";
            imports = [ v ];
            _class = "flake";
        });
    };
in {
    imports = [ ./modules.nix ];
    options = {
        flake = lib.mkOption {
            type = lib.types.submoduleWith {
                modules = [
                    (flake-parts-lib.mkAliasOptionModule [ "flakeModule" ] [ "flakeModules" "default" ])
                    ({ config, ... }: {
                        options.flakeModules = flakeModulesOption;
                        config.modules.flake = lib.mkDefault config.flakeModules;
                    })
                ];
            };
        };
    };
}
