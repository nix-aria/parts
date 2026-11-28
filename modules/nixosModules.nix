{ lib, moduleLocation, ... }: {
    options.flake.nixosModules = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.deferredModule;
        default = { };
        apply = lib.mapAttrs (k: v: {
            _class = "nixos";
            _file = "${toString moduleLocation}#nixosModules.${k}";
            imports = [ v ];
        });
    };
}
