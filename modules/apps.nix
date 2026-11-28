{ lib, flake-parts-lib, ... }:
let
    inherit (lib) mkOption types;

    programType = types.coercedTo derivationType lib.getExe types.str;
    derivationType = types.package // { check = lib.isDerivation; };

    appType = types.submodule {
        options = {
            type = mkOption {
                type = types.enum [ "app" ];
                default = "app";
            };
            program = mkOption {
                type = programType;
            };
            meta = mkOption {
                type = types.lazyAttrsOf types.raw;
                default = { };
            };
        };
    };
in
flake-parts-lib.mkTransposedPerSystemModule {
    name = "apps";
    option = mkOption {
        type = types.lazyAttrsOf appType;
        default = { };
    };
    file = ./apps.nix;
}
