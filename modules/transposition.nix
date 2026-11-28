{ config, lib, ... }:
let
    inherit (lib) filterAttrs mapAttrs mkOption types;
    inherit (lib.strings) escapeNixIdentifier;

    transpositionModule = {
        options = {
            adHoc = mkOption {
                type = types.bool;
                default = false;
            };
        };
    };

    perInputAttributeError = { flake, attrName, system }:
        let
            attrPath = "${escapeNixIdentifier attrName}.${escapeNixIdentifier system}";
            flakeIdentifier =
                if flake._type or null != "flake"
                then
                    throw "An attempt was made to access attribute ${attrPath} on a value that's supposed to be a flake, but may not be a proper flake."
                else
                    builtins.addErrorContext "while trying to find out how to describe what is supposedly a flake, whose attribute ${attrPath} was accessed but does not exist" (
                        toString flake.outPath
                    );
            alternateAttrNameHint =
                if attrName == "packages" && flake?legacyPackages
                then
                    "\nIt does define legacyPackages; try that instead?"
                else "";
        in
        if flake?${attrName}
        then
            throw ''
                Attempt to access ${attrPath} of flake ${flakeIdentifier}, but it does not have it.
                It does have attribute ${escapeNixIdentifier attrName}, so it appears that it does not support system type ${escapeNixIdentifier system}.
            ''
        else
            throw ''
                Attempt to access ${attrPath} of flake ${flakeIdentifier}, but it does not have attribute ${escapeNixIdentifier attrName}.${alternateAttrNameHint}
            '';
in
{
    options.transposition = mkOption {
        type = types.lazyAttrsOf (types.submoduleWith { modules = [ transpositionModule ]; });
    };

    config = {
        flake = mapAttrs
            (attrName: _:
                mapAttrs
                    (system: v: v.${attrName} or (abort ''
                        Could not find option ${attrName} in the perSystem module. It is required to declare such an option whenever transposition.<name> is defined (and in this instance <name> is ${attrName}).
                    ''))
                    config.allSystems
            )
            config.transposition;

        perInput = system: flake: mapAttrs
            (attrName: _:
                flake.${attrName}.${system} or (
                    throw (perInputAttributeError { inherit system flake attrName; })
                )
            )
            config.transposition;

        perSystem = {
            options = mapAttrs
                (k: v: mkOption { })
                (filterAttrs (k: v: v.adHoc) config.transposition);
        };
    };
}
