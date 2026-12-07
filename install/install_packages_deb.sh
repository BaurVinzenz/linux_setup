#!/usr/bin/env bash
# script to install basic packages on debian distros

# packages to install (some may already be pre-installed or overlap with
# meta-packages, listed explicitly for full transparency)
packages=(
    clang
    flameshot
    g++
    gcc
    gdb
    git
    git-lfs
    make
    nnn
    python3
    source-highlight
    tree
    valgrind
    vim
    xdg-utils
)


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
        echo ''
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

# allow exit
echo 'by executing this script following packages will be installed:'
echo "${packages[@]}"
if ! confirm 'are you sure you want to continue?' 'y'; then
    echo 'exit'
    exit
fi
echo ''

echo 'refreshing available packages:'
sudo apt-get update
echo ''

# allow upgrade of existing packages
if confirm 'do you want to upgrade already installed packages?' 'n'; then
    echo 'upgrading existing packages:'
    sudo apt-get upgrade
else
    echo 'proceeding without upgrade of existing packages'
fi
echo ''

# install packages
for i in "${!packages[@]}"; do
    echo "installing package [$((i + 1))/${#packages[@]}]: ${packages[i]}"
    sudo apt-get install "${packages[i]}"
    if [ "$((i + 1))" -lt "${#packages[@]}" ]; then
        echo ''
    fi
done
