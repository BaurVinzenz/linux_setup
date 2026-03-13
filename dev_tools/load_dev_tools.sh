#!/usr/bin/env bash
# load_dev_tools.sh - dynamically load all helper dev tools in this directory

# define interactive tools for aliasing
interactive_tools=(git_bm git_sm)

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
    alias "$t"="$full_path"
done
