#!/usr/bin/env bash
# load_dev_tools.sh - dynamically load all helper dev tools in this directory

# ensure validity of debug variable (default to false)
dbg_bashrc_source=${dbg_bashrc_source:-false}


# allow override via environment variable of default path to dev tools 
# defined in .bashrc (absolute path)
tools_include_path=${tools_include_path:-"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"}


# check if tools directory exists
if [ ! -d "$tools_include_path" ]; then
    [ "$dbg_bashrc_source" = true ] && echo "err: dev tools directory '$tools_include_path' not found"
    return 1
fi


# load all helper scripts in this directory but 
# skip this loader and interactive tools
for tool in "$tools_include_path"/*.sh; do
    # skip if not a regular file
    [ -f "$tool" ] || continue

    # skip loader itself
    [ "$(basename "$tool")" == "$(basename "${BASH_SOURCE[0]}")" ] && continue

    # skip interactive tools
    case "$(basename "$tool")" in
        git_bm) continue ;;
    esac

    # strip BOM if present
    sed -i '1s/^\xEF\xBB\xBF//' "$tool"

    # source the helper
    . "$tool"

    [ "$dbg_bashrc_source" = true ] && echo "loaded: $tool"
done
