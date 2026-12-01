{ lib, ... }: let
    inherit (lib) mkOption types;

    mkOptionFunc = default_args: args: mkOption (default_args // args);

    o-types = let
        any = types.raw;

        types-to-generate = {
            any = any;
            module = types.deferredModule;
        };

        generators = {
            Attrs = type: mkOptionFunc {
                type = types.lazyAttrsOf type;
                default = { };
            };
        };
    in (builtins.listToAttrs (
        builtins.concatLists (builtins.attrValues (builtins.mapAttrs (generator_name: generator: (
            map (name: {
                name = name + generator_name;
                value = generator types-to-generate."${name}";
            }) (builtins.attrNames types-to-generate) )
        ) generators))
    )) // {
        inherit any;
    };

in {
    flake.opts = {
        inherit mkOption mkOptionFunc types;

        mkOptionsModule = options: ({...}: {
            options.flake = options;
        });
    } // o-types;
}
