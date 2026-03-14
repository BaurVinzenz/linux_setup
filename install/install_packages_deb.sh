# script to install basic packages on debian distros

packages=(
    g++
    gcc
    geany
    git
    make
    nnn
    python3
    tree
    vim
)

# allow exit
echo 'by executing this script following packages will be installed:'
echo "${packages[@]}"
echo -n 'are you sure you want to continue? (y / n): '
read inp
if [[ "$inp" != @('y'|'Y') ]]; then
    echo 'exit'
    exit
fi
echo ''

echo 'refreshing available packages:'
sudo apt-get update
echo ''

# allow upgrade of existing packages
echo -n 'do you want to upgrade already installed packages? (y / n): '
read inp
if [[ "$inp" == @('y'|'Y') ]]; then
    echo 'upgrading existing packages:'
    sudo apt-get upgrade
else
    echo 'proceeding without upgrade of existing packages'
fi
echo ''

# install packages
for i in ${!packages[@]}; do
    echo "installing package [$((i + 1))/${#packages[@]}]: ${packages[i]}"
    sudo apt-get install "${packages[i]}"
    if [ "$((i + 1))" -lt "${#packages[@]}" ]; then
        echo ''
    fi
done
