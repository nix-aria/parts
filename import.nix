let
    inherit (builtins)
        stringLength
        substring
        replaceStrings
        readDir
        mapAttrs
        attrNames
        concatMap
        foldl'
        hasAttr;

    hasPrefix = prefix: str:
        substring 0 (stringLength prefix) str == prefix;

    hasSuffix = suffix: str: let
        n = stringLength suffix;
        len = stringLength str;
    in
        len >= n && substring (len - n) n str == suffix;

    contains = substr: str:
        substr == "" ||
        replaceStrings [ substr ] [ "" ] str != str;

    traverse = dir: filter: handlers: let
        go = dir: depth: let
            entries = readDir dir;

            collect = name: let
                type = entries.${name};
                path = {
                    inherit name type depth;
                    directory = dir;
                    full = dir + "/${name}";

                    isDirectory = type == "directory";
                    isFile = type == "regular";
                    isSymlink = type == "symlink";
                };
            in
                if !(filter path) then
                    [ ]
                else if path.isDirectory then
                    [ (handlers.directory path (
                        go path.full (depth + 1)
                    )) ]
                else if path.isFile then
                    [ (handlers.file path) ]
                else
                    [ ];
        in
            handlers.combine dir (concatMap collect (attrNames entries));
    in
        go dir 1;

    nixFilter = filter: path:
        filter path
        && (
            path.isDirectory
            || (path.isFile && hasSuffix ".nix" path.name)
        );

    defaultFilter = path:
        !(hasPrefix "_" path.name)
        && path.name != "default.nix";

    # ---------------------------------------- #

    walk = dir: filter:
        traverse dir (nixFilter filter) {
            directory = _: children: children;
            file = path: [ path.full ];
            combine = _: builtins.concatLists;
        };

    list = path: filter:
        map import (walk path filter);

    set = dir: filter:
        traverse dir (nixFilter filter) {
            directory = path: children: {
                inherit (path) name;
                value = children;
            };

            file = path: {
                name = substring 0 (stringLength path.name - 4) path.name;
                value = import path.full;
            };

            combine = dir: foldl' (acc: entry:
                if hasAttr entry.name acc then
                    throw "import: duplicate attribute '${entry.name}' in '${toString dir}'"
                else
                    acc // { ${entry.name} = entry.value; }
            ) { };
        };

    # ---------------------------------------- #

    mkLoader = args @ { filter, useDefaultFilter }: let
        override = args.override or (_: _);

        effectiveFilter = path:
            (!useDefaultFilter || defaultFilter path)
            && filter path;

        importlib = {
            __functor = _: overrides: mkLoader (args // overrides);

            lib = {
                inherit defaultFilter;
                inherit hasPrefix hasSuffix contains;
                inherit walk traverse;
                raw = { inherit list set; };
            };

            config = args;
            filter = effectiveFilter;

            list = dir: list dir effectiveFilter;
            set = dir: set dir effectiveFilter;

            callList = args: dir:
                map (m: m args) (list dir effectiveFilter);

            callSet = args: dir:
                mapAttrs (_: m: m args) (set dir effectiveFilter);
        };
    in importlib // override importlib;
in
    mkLoader {
        filter = _: true;
        useDefaultFilter = true;
    }
