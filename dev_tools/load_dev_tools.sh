#!/usr/bin/env bash
# load_dev_tools.sh - dynamically load all helper dev tools in this directory

# config
interactive_tools=(git_bm git_sm makefile_gen.py)

# debug log helper (shadowing update_setup.sh style)
log_debug() {
    [[ "$DEV_DEBUG" == "true" ]] && echo -e "\e[2m[LOADER] $1\e[0m"
}

# absolute path to this directory
tools_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export tools_include_path="$tools_dir"  # export for convenience to allow quick access via command line

# check if tools directory exists
if [ ! -d "$tools_dir" ]; then
    [[ "$DEV_DEBUG" == "true" ]] && echo -e "\e[31m[LOADER-ERR] directory '$tools_dir' not found\e[0m"
    return 1
fi

log_debug "scanning directory: $tools_dir"

# source shell scripts (*.sh)
for tool_file in "$tools_dir"/*.sh; do
    [ -f "$tool_file" ] || continue
    
    # skip the loader itself
    [[ "$(basename "$tool_file")" == "$(basename "${BASH_SOURCE[0]}")" ]] && continue

    # ensure file is executable and clean up if necessary
    chmod +x "$tool_file"
    sed -i '1s/^\xEF\xBB\xBF//; s/\r$//' "$tool_file" 2>/dev/null

    case "$(basename "$tool_file")" in
        git_bm|git_sm) 
            log_debug "alias target identified: $(basename "$tool_file")" 
            ;;
        *) 
            if . "$tool_file"; then
                log_debug "sourced: $(basename "$tool_file")"
            else
                echo -e "\e[31m[LOADER-ERR] failed to source: $(basename "$tool_file")\e[0m"
            fi
            ;;
    esac
done

# create aliases
for t in "${interactive_tools[@]}"; do
    full_file="$tools_dir/$t"
    
    if [ -f "$full_file" ]; then
        chmod +x "$full_file"
        alias_name="${t%.py}"
        
        if [[ "$t" == *.py ]]; then
            alias "$alias_name"="python3 $full_file"
            log_debug "alias created: $alias_name (python3)"
        else
            alias "$alias_name"="$full_file"
            log_debug "alias created: $alias_name (shell)"
        fi
    else
        log_debug "skipped: $t not found in $tools_dir"
    fi
done

log_debug "all dev tools processed"
