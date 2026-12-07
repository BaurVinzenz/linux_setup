#!/usr/bin/env bash
# load_dev_tools.sh - source *.sh libraries and expose interactive tools as aliases

# interactive executables in this directory to expose as shell commands
# ('.py' entries are wrapped with python3)
interactive_tools=(git_bm git_sm)


# debug log helper (matches update_setup.sh style)
log_debug() {
    [[ "$DEV_DEBUG" == "true" ]] && echo -e "\e[2m[LOADER] $1\e[0m"
}


# --- main ---------------------------------------------------------------------

# absolute path to this directory
tools_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export tools_include_path="$tools_dir"  # exported for quick command-line access

# verify tools directory exists
if [ ! -d "$tools_dir" ]; then
    [[ "$DEV_DEBUG" == "true" ]] && echo -e "\e[31m[LOADER-ERR] directory '$tools_dir' not found\e[0m"
    return 1
fi

log_debug "scanning directory: $tools_dir"


# source all shell function libraries (*.sh)
for tool_file in "$tools_dir"/*.sh; do
    [ -f "$tool_file" ] || continue

    # skip the loader itself
    [[ "$(basename "$tool_file")" == "$(basename "${BASH_SOURCE[0]}")" ]] && continue

    # ensure executable bit is set and sanitize UTF-8 BOM + CRLF line endings
    chmod +x "$tool_file"
    sed -i '1s/^\xEF\xBB\xBF//; s/\r$//' "$tool_file" 2>/dev/null

    if . "$tool_file"; then
        log_debug "sourced: $(basename "$tool_file")"
    else
        echo -e "\e[31m[LOADER-ERR] failed to source: $(basename "$tool_file")\e[0m"
    fi
done


# expose interactive scripts as shell aliases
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
