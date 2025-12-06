# script to setup / update basic machine preferences 

# array of repository configuration files
a=( ".bashrc" ".vimrc" )

echo "updating user bash and vim configuration"

# collect existing setup files
a2=()
for f in ${a[@]}; do
    if test -f ~/$f; then
        a2=("${a2[@]}" "$f")
    fi
done

# allow exit
if ! [ ${#a2[@]} -eq 0 ]; then
    echo "by executing this script following local files will be overwritten:"
    echo "${a2[@]}"
    echo -n "are you sure you want to continue (y / n): "
    read inp
    if [[ "$inp" = @("n"|"N") ]]; then
        echo "exit"
        exit
    fi     
    echo ""
fi

# update / copy setup files
for f in ${a[@]}; do
    if [ -e $f ]; then
        if [ "$f" = ".bashrc" ]; then
            tools_include_path="$(pwd)/shell_tools/"
            echo "adding tool include path '$tools_include_path' to .bashrc"
            printf "# include path for tools:\ntools_include_path=$tools_include_path\n" | cat - .bashrc > tmp && mv tmp ~/.bashrc
        else
            cp $f ~/$f
        fi 
        echo "$f copied to home directory"
    else
        echo "setup config error: ${f} not found, skipped"
    fi
done
echo ""

echo "update successful"
echo "run 'source ~/.bashrc' to reload bash configuration"
