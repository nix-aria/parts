{ config, lib, flake-parts-lib, self, ... }: let
    inherit (lib) genAttrs mapAttrs mkOption types;
    inherit (lib.strings) escapeNixIdentifier;
    inherit (flake-parts-lib) mkPerSystemType;
    rootConfig = config;

    throwAliasError' = param: throw ''
        `${param}` (without `'`) is not a `perSystem` module argument, but a
        module argument of the top level config.

        The following is an example usage of `${param}`. Note that its binding
        is in the `top` parameter list, which is declared by the top level module
        rather than the `perSystem` module.

        top@{ config, lib, ${param}, ... }: {
            perSystem = { config, ${param}', ... }: {
            # in scope here:
            #  - ${param}
            #  - ${param}'
            #  - config (of perSystem)
            #  - top.config (note the `top@` pattern)
            };
        }
    '';

    throwAliasError = param: throw ''
        `${param}` is not a `perSystem` module argument, but a module argument of
        the top level config.

        The following is an example usage of `${param}`. Note that its binding
        is in the `top` parameter list, which is declared by the top level module
        rather than the `perSystem` module.

        top@{ config, lib, ${param}, ... }: {
            perSystem = { config, ... }: {
            # in scope here:
            #  - ${param}
            #  - config (of perSystem)
            #  - top.config (note the `top@` pattern)
            };
        }
    '';
in {
    options = {
        systems = mkOption {
            type = types.listOf types.str;
        };

        perInput = mkOption {
            type = types.functionTo (types.functionTo (types.lazyAttrsOf types.unspecified));
        };

        perSystem = mkOption {
            type = mkPerSystemType ({ system, ... }: {
                _file = ./perSystem.nix;
                config = {
                    _module.args.inputs' =
                        mapAttrs (inputName: input:
                            builtins.addErrorContext "while retrieving system-dependent attributes for input ${escapeNixIdentifier inputName}" (
                            if input._type or null == "flake"
                                then rootConfig.perInput system input
                            else
                                throw "Trying to retrieve system-dependent attributes for input ${escapeNixIdentifier inputName}, but this input is not a flake. Perhaps flake = false was added to the input declarations by mistake, or you meant to use a different input, or you meant to use plain old inputs, not inputs'."
                        )) self.inputs;

                    _module.args.self' =
                        builtins.addErrorContext "while retrieving system-dependent attributes for a flake's own outputs" (
                            rootConfig.perInput system self
                        );

                    _module.args = {
                        self = throwAliasError' "self";
                        inputs = throwAliasError' "inputs";
                        getSystem = throwAliasError "getSystem";
                        withSystem = throwAliasError "withSystem";
                        moduleWithSystem = throwAliasError "moduleWithSystem";
                    };
                };
            });

            apply = modules: system:
                (lib.evalModules {
                    modules = [ modules ];
                    prefix = [ "perSystem" system ];
                    specialArgs = { inherit system; };
                    class = "perSystem";
                }).config;
        };

        allSystems = mkOption {
            type = types.lazyAttrsOf types.unspecified;
            internal = true;
        };
    };

    config = {
        allSystems = genAttrs config.systems config.perSystem;
        _module.args.getSystem = system: config.allSystems.${system} or (config.perSystem system);
    };
}
