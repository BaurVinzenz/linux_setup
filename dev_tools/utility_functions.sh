#!/usr/bin/env bash
# utility_functions.sh - general-purpose shell helper functions

C_RESET='\033[0m'
C_RED='\033[31m'
C_BLUE='\033[1;34m'


# make new directory and enter it
mkcd() {
    if [[ "$#" -ne 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting one"
        return 1
    fi
    mkdir -p "$1" && cd "$1" || return 1
}


# remove UTF-8 BOM from a file
rm_bom() {
    if [[ "$#" -ne 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting one"
        return 1
    fi
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid file name"
        return 1
    fi
    sed -i '1s/^\xEF\xBB\xBF//' "$file"
}


# delete complete directories, asks for every directory - requires at least one argument
# note: no sudo, a root-owned directory has to be removed explicitly with sudo rm
rmd() {
    if [[ "$#" -lt 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting at least one"
        return 1
    fi

    local arg
    for arg in "$@"; do
        if [[ ! -d "$arg" ]]; then
            echo -e "${C_RED}err:${C_RESET} '$arg' is not a directory"
            return 1
        fi
    done

    # a declined directory is skipped, the others are still asked
    local resp
    local ret=0
    for arg in "$@"; do
        read -r -p "delete directory '$arg' and its content? [y/N]: " resp || { echo ""; return 1; }
        if [[ "$resp" =~ ^[Yy]$ ]]; then
            rm -rf -- "$arg" || ret=1
        fi
    done

    return "$ret"
}


# unzip file into new directory with same base name
uzd() {
    if [[ "$#" -ne 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting one"
        return 1
    fi
    local target="${1%.zip}"
    unzip "$1" -d "${target##*/}"
}


# check for memory leaks
check_leaks() {
    if ! command -v valgrind >/dev/null 2>&1; then
        echo -e "${C_RED}err:${C_RESET} valgrind not installed (sudo apt-get install valgrind)"
        return 1
    fi

    local target=${1:-"prog"} # search for default 'prog'

    if [[ ! -f "$target" ]]; then
        echo -e "${C_RED}err:${C_RESET} binary '$target' not found - build it first"
        return 1
    fi

    echo -e "${C_BLUE}running valgrind on $target...${C_RESET}"
    valgrind --leak-check=full \
             --show-leak-kinds=all \
             --track-origins=yes \
             ./"$target"
}
