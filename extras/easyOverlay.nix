toplevel@{ lib, flake-parts-lib, getSystem, ... }: {
    options = {
        perSystem = flake-parts-lib.mkPerSystemOption ({ extendModules, pkgs, ... }: {
            _file = ./easyOverlay.nix;
            options = {
                extendModules = lib.mkOption {
                    type = lib.types.raw;
                    default = extendModules;
                    internal = true;
                };
                overlayAttrs = lib.mkOption {
                    type = lib.types.lazyAttrsOf lib.types.raw;
                    default = { };
                };
            };

            config._module.args.final = lib.mkDefault (pkgs.extend toplevel.config.flake.overlays.default);
        });
    };

    config = {
        flake.overlays.default = final: prev: let
            system = prev.stdenv.hostPlatform.system or (prev.system or (
                throw "Could not determine the `hostPlatform` of Nixpkgs. Was this overlay loaded as a Nixpkgs overlay, or was it loaded into something else?"
            ));
            perSys = (getSystem system).extendModules {
                modules = [{
                    _file = "flake-parts#flakeModules.easyOverlay/overlay-overrides";
                    _module.args.pkgs = lib.mkForce prev;
                    _module.args.final = lib.mkForce final;
                }];
            };
        in perSys.config.overlayAttrs;
    };
}
