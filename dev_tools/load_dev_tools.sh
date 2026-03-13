#!/usr/bin/env bash
# load_dev_tools.sh - dynamically load all helper dev tools in this directory

# debug flag default
dbg_bashrc_source=${dbg_bashrc_source:-false}

# tools
interactive_tools=(git_bm git_sm makefile_gen.py)

# allow override via environment variable of default path to dev tools 
# defined in .bashrc (absolute path)
tools_include_path=${tools_include_path:-"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"}

# check if tools directory exists
if [ ! -d "$tools_include_path" ]; then
    [ "$dbg_bashrc_source" = true ] && echo "err: dev tools directory '$tools_include_path' not found"
    return 1
fi

# load all helper scripts in this directory, skip loader itself
for tool in "$tools_include_path"/*.sh; do
    [ -f "$tool" ] || continue                   # skip if not regular file
    [ "$(basename "$tool")" == "$(basename "${BASH_SOURCE[0]}")" ] && continue

    # strip BOM if present
    sed -i '1s/^\xEF\xBB\xBF//' "$tool"

    # make script executable
    chmod +x "$tool"

    # source helper scripts (non-interactive)
    case "$(basename "$tool")" in
        git_bm|git_sm) ;;    # skip interactive tools for sourcing
        *) . "$tool" ;;
    esac

    [ "$dbg_bashrc_source" = true ] && echo "loaded: $tool"
done


# automatically alias interactive tools
for t in "${interactive_tools[@]}"; do
    full_path="$tools_include_path/$t"
    [ -f "$full_path" ] && chmod +x "$full_path"  # ensure executable

    # drop .py extension for alias
    alias_name="${t%.py}"

    # check if tool is python script
    if [[ "$t" == *.py ]]; then
        alias "$alias_name"="python3 $full_path"
    else
        alias "$alias_name"="$full_path"
    fi
done


export DEV_TOOLS_FULLY_OPERATIONAL=true
