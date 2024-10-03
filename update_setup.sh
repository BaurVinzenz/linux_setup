# script to setup / update basic machine preferences 

# array of repository configuration files
a=( ".bashrc" ".vimrc" ".public_aliases" )

echo "updating user bash and vim configuration"

a2=()
for f in ${a[@]}; do
    if test -f ~/$f; then
        a2=("${a2[@]}" "$f")
    fi
done
if ! [ ${#a2[@]} -eq 0 ]; then
    echo "by executing this script following local files will be overwritten:"
    echo "${a2[@]}"
    echo -n "are you sure you want to continue (y / n): "
    read inp
    if [[ "$inp" = @("n"|"N") ]]; then
        echo "exit"
        exit
    fi     
fi

for f in ${a[@]}; do
    if [ -e $f ]; then
        if test -f ~/${f}; then
            echo "${f} updated"
        else
            echo "${f} copied"
        fi
        cp $f ~/$f
    else
        echo "error: ${f} not found, skipped"
    fi
done

echo "update successful"
echo "run 'source ~/.bashrc' to reload bash configuration"

