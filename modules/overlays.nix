{ lib, ... }:
let
    inherit (lib) types;
in
{
    options.flake.overlays = lib.mkOption {
        type = types.lazyAttrsOf (types.uniq (types.functionTo (types.functionTo (types.lazyAttrsOf types.unspecified))));
        apply = lib.mapAttrs (_k: f: final: prev: f final prev);
        default = { };
    };
}
