[[ -n "$UTILITY_FUNCTIONS_LOADED" ]] && return
export UTILITY_FUNCTIONS_LOADED=true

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
remove_bom() {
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


# delete complete directories - requires at least one argument
rmd() {
    if [[ "$#" -lt 1 ]]; then
        echo -e "${C_RED}err:${C_RESET} invalid number of input arguments - expecting at least one"
        return 1
    fi
    for arg in "$@"; do
        sudo rm -rf "$arg"
    done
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
