# script to update basic machine setup

setup_files_cfg=( '.bashrc' '.vimrc' )  # array of configuration files
backup_dir_name=backup  # name of directory for backup of current config files

echo 'updating configuration'

# collect existing setup files in home directory to be updated
existing_setup_files=()
for f in ${setup_files_cfg[@]}; do
    if test -f ~/$f; then
        existing_setup_files=("${existing_setup_files[@]}" "$f")
    fi
done

# allow exit and backup
if ! [ ${#existing_setup_files[@]} -eq 0 ]; then
    echo 'by executing this script following existing setup files will be replaced:'
    echo "${existing_setup_files[@]}"

    echo -n 'are you sure you want to continue? (y / n): '
    read inp
    if [[ "$inp" != @("y"|"Y") ]]; then
        echo "exit"
        exit
    fi

    echo -n 'do you want to create a backup of current setup? (y / n): '
    read inp
    if [[ "$inp" != @("n"|"N") ]]; then
        cwd=$(pwd)
        if [ ! -d ${backup_dir_name} ]; then mkdir ${backup_dir_name}; fi
        for f in ${existing_setup_files[@]}; do
            cp ~/$f ${backup_dir_name}/.
            echo "saved copy of ~/${f} to '${cwd}/${backup_dir_name}'"
        done
    else
        echo 'proceeding without backup'
    fi
fi

# update / copy setup files
for f in ${setup_files_cfg[@]}; do
    if [ -e $f ]; then
        if [ "$f" = ".bashrc" ]; then
            tools_include_path="$(pwd)/shell_tools/"
            echo "adding tool include path '$tools_include_path' to .bashrc"
            printf "# include path for tools:\ntools_include_path=$tools_include_path\n" | cat - .bashrc > tmp_bashrc && mv tmp_bashrc ~/.bashrc
        else
            cp $f ~/$f
        fi 
        echo "$f copied to home directory"
    else
        echo "setup config error: $f not found, skipped"
    fi
done

echo 'update successful'
echo "run 'source ~/.bashrc' to reload bash configuration"
