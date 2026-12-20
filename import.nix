let
    inherit (builtins)
        stringLength
        substring
        replaceStrings
        readDir
        attrNames
        concatMap
        foldl'
        hasAttr;

    hasPrefix = prefix: value: let
        str = toString value;
    in
        substring 0 (stringLength prefix) str == prefix;

    hasSuffix = suffix: value: let
        str = toString value;
        n = stringLength suffix;
        len = stringLength str;
    in
        len >= n && substring (len - n) n str == suffix;

    contains = substr: value: let
        str = toString value;
    in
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

    rawList = dir: filter: map import (walk dir filter);
    rawCallList = args: dir: filter: map (m: m args) (rawList dir filter);

    rawSetWith = load: dir: filter:
        traverse dir (nixFilter filter) {
            directory = path: children: {
                inherit (path) name;
                value = children;
            };

            file = path: {
                name = substring 0 (stringLength path.name - 4) path.name;
                value = load path.full;
            };

            combine = dir: foldl' (acc: entry:
                if hasAttr entry.name acc then
                    throw "import: duplicate attribute '${entry.name}' in '${toString dir}'"
                else
                    acc // { ${entry.name} = entry.value; }
            ) { };
        };

    rawSet = rawSetWith import;
    rawCallSet = args: dir: rawSetWith (path: (import path) args) dir;

    # ---------------------------------------- #

    mkLoader = args @ { filter, useDefaultFilter, override ? (_:_) }: let
        effectiveFilter = path:
            (!useDefaultFilter || defaultFilter path)
            && filter path;

        importlib = {
            __functor = _: overrides: mkLoader (args // overrides);

            lib = {
                inherit defaultFilter;
                inherit hasPrefix hasSuffix contains;
                inherit walk traverse;
                setWith = rawSetWith;
                raw = {
                    list = rawList;
                    callList = rawCallList;
                    set = rawSet;
                    callSet = rawCallSet;
                };
            };

            config = args;
            filter = effectiveFilter;

            list = dir: rawList dir effectiveFilter;
            callList = args: dir: rawCallList args dir effectiveFilter;

            set = dir: rawSet dir effectiveFilter;
            callSet = args: dir: rawCallSet args dir effectiveFilter;
        };
    in importlib // override importlib;
in
    mkLoader {
        filter = _: true;
        useDefaultFilter = true;
    }
