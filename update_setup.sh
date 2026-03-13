#!/usr/bin/env bash
# update_setup.sh - safely update basic machine setup

setup_files=( '.bashrc' '.vimrc' )  # configuration files to update
backup_dir_name=".backup"           # hidden backup directory

# determine the absolute path of this repository
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# set the absolute path to the loader
loader_path="$repo_root/dev_tools/load_dev_tools.sh"
# target bashrc
bashrc_file="$HOME/.bashrc"

# scan for existing setup files in home directory
existing_setup_files=()
for f in "${setup_files[@]}"; do
    [ -f ~/"$f" ] && existing_setup_files+=("$f")
done

# allow user to exit or create backup
if [ ${#existing_setup_files[@]} -gt 0 ]; then
    echo "by executing this script, the following existing setup files will be replaced:"
    printf '  %s\n' "${existing_setup_files[@]}"

    # confirm replacement
    echo -n "are you sure you want to continue? (y/n): "
    read -r inp
    [[ ! "$inp" =~ ^[Yy]$ ]] && { echo "Exit"; exit 1; }

    # optionally backup
    echo -n "do you want to create a backup of current setup? (y/n): "
    read -r inp
    if [[ ! "$inp" =~ ^[Nn]$ ]]; then
        [ ! -d "$backup_dir_name" ] && mkdir "$backup_dir_name"
        for f in "${existing_setup_files[@]}"; do
            cp ~/"$f" "$backup_dir_name"/
            echo "Saved copy of ~/$f to '$PWD/$backup_dir_name'"
        done
    else
        echo "proceeding without backup"
    fi
fi

# copy setup files
for f in "${setup_files[@]}"; do
    src="$repo_root/config/$f"
    if [ -e "$src" ]; then
        cp "$src" ~/"$f"
        # remove BOM if present
        sed -i '1s/^\xEF\xBB\xBF//' ~/"$f"
        echo "$f copied to home directory"
    else
        echo "setup config error: $f not found in repo/config, skipped"
    fi
done

# ensure the loader is executable
loader="$repo_root/dev_tools/load_dev_tools.sh"
if [ -f "$loader" ]; then
    chmod +x "$loader"
    echo "ensured loader is executable: $loader"
fi

# ensure loader is referenced in .bashrc
loader_line="[ -f \"$loader_path\" ] && . \"$loader_path\""

# fix line endings first (avoid CRLF issues)
sed -i 's/\r$//' "$bashrc_file"

# append loader reference if missing
if ! grep -q "load_dev_tools.sh" "$bashrc_file"; then
    echo "loader reference missing, appending to $bashrc_file..."
    
    # add loader line to bashrc
    printf "\n# load dev tools (added by update_setup.sh)\n" >> "$bashrc_file"
    printf "%s\n" "$loader_line" >> "$bashrc_file"
    echo "added dev tools loader reference to ~/.bashrc"
else
    echo "dev tools loader reference already present in $bashrc_file - skipping"
fi

# optionally run install_packages_deb.sh for full setup
install_script="$repo_root/install/install_packages_deb.sh"
if [ -f "$install_script" ]; then
    chmod +x "$install_script"
    echo "ensured install script is executable: $install_script"
    echo -n "do you want to run full package installation now? (y/n): "
    read -r inp
    if [[ "$inp" =~ ^[Yy]$ ]]; then
        bash "$install_script"
    else
        echo "skipped package installation"
    fi
fi

echo ""
echo -e "\e[1;34mupdate finished - run 'source ~/.bashrc' to reload bash configuration\e[0m"
