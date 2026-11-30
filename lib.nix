{ lib, builtinModules }:
let
    inherit (lib)
        mkOption
        showOption
        throwIf
        types
        getAttrFromPath
        setAttrByPath
        attrByPath
        optionalAttrs
    ;

    flake-parts-lib = {
        evalFlakeModule = args@{ inputs ? self.inputs, specialArgs ? { }, self ? inputs.self, moduleLocation ? self.outPath + "/flake.nix"}:
        let
            inputsPos = builtins.unsafeGetAttrPos "inputs" args;
            errorLocation = args.moduleLocation or (
                if inputsPos != null
                then inputsPos.file
                else if args?inputs.self.outPath
                then args.inputs.self.outPath + "/flake.nix"
                else "<mkFlake argument>"
            );
        in
        throwIf (!args?self && !args?inputs) ''
        When invoking flake-parts, you must pass in the flake output arguments.
        '' (
            module: lib.evalModules {
                specialArgs = {
                    inherit self flake-parts-lib moduleLocation;
                    inputs = args.inputs or self.inputs;
                } // specialArgs;
                modules = builtins.attrValues builtinModules ++ [ (lib.setDefaultModuleLocation errorLocation module) ];
                class = "flake";
            }
        );

        defaultModule = maybeFlake:
            if maybeFlake._type or null == "flake"
            then maybeFlake.flakeModules.default or maybeFlake
            else maybeFlake;

        mkFlake = args: module:
        let
            eval = flake-parts-lib.evalFlakeModule args module;
        in
        eval.config.processedFlake;

        mkPerSystemType = module: types.deferredModuleWith {
            staticModules = [ module ];
        };

        mkPerSystemOption = module: mkOption {
            type = flake-parts-lib.mkPerSystemType module;
        };

        mkTransposedPerSystemModule = { name, option, file }: {
            _file = file;
            options = {
                flake.${name} = mkOption {
                    type = types.attrsWith {
                        elemType = option.type;
                        lazy = true;
                        placeholder = "system";
                    };
                    default = { };
                };

                perSystem = flake-parts-lib.mkPerSystemOption {
                    _file = file;
                    options.${name} = option;
                };
            };

            config.transposition.${name} = { };
        };

        mkSubmoduleOptions = options: lib.mkOption {
            type = lib.types.submoduleWith {
                shorthandOnlyDefinesConfig = false;
                modules = [{ inherit options; }];
            };
        };

        mkAliasOptionModule = from: to: { config, options, ... }:
        let
            fromOpt = getAttrFromPath from options;
            toOf = attrByPath to (abort "Renaming error: option `${showOption to}' does not exist.");
            toType = let opt = attrByPath to { } options; in opt.type or (types.submodule { });
        in {
            options = setAttrByPath from (mkOption
                {
                    visible = true;
                    apply = x: (toOf config);
                } // optionalAttrs (toType != null) {
                type = toType;
            });
            config = lib.modules.mkAliasAndWrapDefsWithPriority (setAttrByPath to) fromOpt;
        };

        inherit (lib.modules) importApply;
        };
in
flake-parts-lib
