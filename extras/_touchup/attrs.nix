{ config, lib, options, docsVisible, ... }: let
    inherit (lib) addErrorContext concatMapAttrs evalModules mkOption types;

    unNull = v: if v == null then { } else v;

    touchupAttrs = v:
        concatMapAttrs (name: value:
            let
                eval = evalModules {
                    prefix = lib.lists.init options.attr.loc; # arbitrary pick
                    specialArgs = {
                    attrName = name;
                    };
                    modules = [
                    (config.attr.${name} or ./attr.nix)
                    (unNull config.any)
                    ];
                };
            in
            if addErrorContext "while figuring out whether to enable '${name}'" eval.config.enable then
            {
                "${name}" = addErrorContext "while touching up attribute '${name}'" (
                    (addErrorContext "while evaluating the touchup configuration for '${name}'" eval.config.touchupApply)
                    (addErrorContext "while evaluating the original value of '${name}'" value)
                );
            } else { }
      ) v;
in {
    options = {
        attr = mkOption {
            type = types.lazyAttrsOf (types.deferredModuleWith {
                staticModules = [ ./attr.nix ];
            });
            default = { };
            visible = docsVisible;
        };
        any = mkOption {
            type = types.nullOr (types.deferredModuleWith {
                staticModules = [ ./attr.nix ];
            });
            default = null;
            visible = docsVisible;
        };

        type = mkOption {
            type = types.raw;
            default = types.raw;
            defaultText = "raw";
        };
        finish = mkOption {
            type = types.functionTo config.type;
            default = v: v;
            defaultText = lib.literalMD "`v: v`, the identity function";
        };

        touchupApply = mkOption {
            internal = true;
            type = types.functionTo types.raw;
            readOnly = true;
        };
    };
    config = {
        _module.args.docsVisible = lib.mkDefault true;
        touchupApply = v:
            config.finish
            (if config.attr != { } || config.any != null
            then
                addErrorContext "while applying touchups from ${options.attr}: ${lib.options.showDefs options.attr.definitionsWithLocations}\n  and from ${options.any}: ${lib.options.showDefs options.any.definitionsWithLocations}"
                (touchupAttrs v)
            else v);
    };
}
