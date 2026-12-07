#!/usr/bin/env bash
# update_setup.sh - safely update basic machine setup

# debug option - set true for setup updates
DEV_DEBUG=true

# config
setup_files=( '.bashrc' '.gitconfig' '.vimrc' )
backup_dir_name=".backup"


# debug log helper
log_debug() {
    [[ "$DEV_DEBUG" == "true" ]] && echo -e "\e[2m[SETUP-DEBUG] $1\e[0m"
}


# ask a yes/no question, enter selects the default (y or n), the end of the
# input is a no
confirm() {
    local question=$1
    local default=$2
    local resp

    if [[ "$default" == "y" ]]; then
        printf '%s [Y/n]: ' "$question"
    else
        printf '%s [y/N]: ' "$question"
    fi

    if ! read -r resp; then
        echo ""
        return 1
    fi

    case "$resp" in
        [Yy]) return 0 ;;
        [Nn]) return 1 ;;
        "")   [[ "$default" == "y" ]] ;;
        *)    return 1 ;;
    esac
}


# --- main ---------------------------------------------------------------------

# determine the absolute paths
repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
loader_file="$repo_dir/dev_tools/load_dev_tools.sh"
bashrc_file="$HOME/.bashrc"
install_file="$repo_dir/install/install_packages_deb.sh"

log_debug "repo_dir identified as: $repo_dir"

# scan for existing files in $HOME
existing_setup_files=()
for f in "${setup_files[@]}"; do
    if [ -f "$HOME/$f" ]; then
        existing_setup_files+=("$f")
        log_debug "found existing setup file: $f"
    fi
done

# allow user to exit or create backup
if [ ${#existing_setup_files[@]} -gt 0 ]; then
    echo "the following setup files will be replaced:"
    printf '  %s\n' "${existing_setup_files[@]}"

    confirm "continue?" "n" || { echo "exit"; exit 1; }

    if confirm "create backup?" "y"; then
        [ ! -d "$backup_dir_name" ] && mkdir -p "$backup_dir_name"
        for f in "${existing_setup_files[@]}"; do
            cp "$HOME/$f" "$backup_dir_name"/
            log_debug "backed up $f to $backup_dir_name"
        done
    else
        log_debug "proceeding without backup"
    fi
fi

# deployment of configuration files
for f in "${setup_files[@]}"; do
    src_file="$repo_dir/config/$f"
    if [ -e "$src_file" ]; then
        cp "$src_file" "$HOME/$f"
        # remove BOM and fix potential CRLF issues
        sed -i '1s/^\xEF\xBB\xBF//' "$HOME/$f"
        sed -i 's/\r$//' "$HOME/$f"
        log_debug "deployed and cleaned $f"
    else
        log_debug "source $f not found in config/ - skipped"
    fi
done

# ensure the loader is executable
if [ -f "$loader_file" ]; then
    chmod +x "$loader_file"
    log_debug "loader made executable: $loader_file"
fi

# check if dev tools loader is already present in bashrc
if ! grep -q "load_dev_tools.sh" "$bashrc_file"; then
    log_debug "adding formatted loader block to $bashrc_file"

    # add include block for dev tools loader to bashrc
    # notice the use of $loader_file directly in the Heredoc
    cat << EOF >> "$bashrc_file"

# load dev tools (added by update_setup.sh)
if [ -f "$loader_file" ]; then
    . "$loader_file"
    [ "\$DEV_DEBUG" = true ] && echo -e "\e[2m[BASHRC] sourced dev_tools successfully\e[0m"
else
    [ "\$DEV_DEBUG" = true ] && echo -e "\e[31m[BASHRC] err: dev_tools loader not found\e[0m"
fi
EOF
    echo "added formatted loader reference to ~/.bashrc"
else
    log_debug "loader reference already present in $bashrc_file"
fi

# run package installation
if [ -f "$install_file" ]; then
    chmod +x "$install_file"
    if confirm "run package installation script?" "n"; then
        bash "$install_file"
    else
        log_debug "skipping package installation"
    fi
fi

# final output
echo ""
echo -e "\e[1;32mSUCCESS: update finished!\e[0m"
echo -e "\e[1;33mRUN: 'source ~/.bashrc' to apply changes\e[0m"
echo -e "\e[2mTIP: 'DEV_DEBUG=true source ~/.bashrc' shows what is loaded at shell start\e[0m"
echo ""
