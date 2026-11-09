C_RESET='\033[0m'
C_RED='\033[31m'

# install .deb files
inst_deb() {
    if [[ "$#" -ne 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting one"
        return 1
    elif [[ "${1##*.}" != "deb" ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid or missing input file extension - expecting '.deb'"
        return 1
    fi
    sudo apt-get install "./${1}"
}


# make new directory and enter it
mkcd() {
    if [[ "$#" -ne 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting one"
        return 1
    fi
    mkdir -p "$1" && cd "$1"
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
    local target=${1:-"prog"} # search for default 'prog'

    if [[ ! -f "$target" ]]; then
        echo -e "\e[31mError: binary '$target' not found - build it first!\e[0m"
        return 1
    fi

    echo -e "\e[1;34mrunning valgrind on $target...\e[0m"
    valgrind --leak-check=full \
             --show-leak-kinds=all \
             --track-origins=yes \
             ./"$target"
}
