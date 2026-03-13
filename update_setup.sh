#!/usr/bin/env bash
# update_setup.sh - safely update basic machine setup

# at the top, source utilities
source "$repo_root/dev_tools/utility_functions.sh"

setup_files=( '.bashrc' '.vimrc' )  # configuration files to update
backup_dir_name=".backup"  # hidden backup directory

# determine the absolute path of this repository
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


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
        # create hidden backup folder if not exists
        [ ! -d "$backup_dir_name" ] && mkdir "$backup_dir_name"
        for f in "${existing_setup_files[@]}"; do
            cp ~/"$f" "$backup_dir_name"/
            echo "Saved copy of ~/$f to '$PWD/$backup_dir_name'"
        done
    else
        echo "proceeding without backup"
    fi
fi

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

# update .bashrc to reference loader dynamically
bashrc_file=~/.bashrc

# define tools include path relative to home
tools_include_path="\$HOME/$(realpath --relative-to="$HOME" "$repo_root/dev_tools")"

# update tools_include_path
sed -i '/^tools_include_path=/d' "$bashrc_file"

# update tools_include_path in .bashrc based on current repo path
printf "\n# dynamically set tools include path based on repo location\n" >> "$bashrc_file"
printf "tools_include_path=%s\n" "$tools_include_path" >> "$bashrc_file"

loader_line='[ -f "$tools_include_path/load_dev_tools.sh" ] && . "$tools_include_path/load_dev_tools.sh"'
grep -Fxq "$loader_line" "$bashrc_file" || printf "\n%s\n" "$loader_line" >> "$bashrc_file"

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
