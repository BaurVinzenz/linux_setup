=============================================================================
# utility aliases and functions
#===============================================================================

# make new dir and enter it
mkcd() {
    if [ "$#" -eq 1 ]; then
        mkdir "$1" && cd "$1"
    fi
}


# delete complete directories - utilize '/*' to delete only contents
rmd () {
    if [ "$#" -lt 1 ]; then
        echo "err: invalid number of input arguments - expecting at least one"
        return 1
    fi
    for arg in "$@"; do
        sudo rm -R "$arg"
    done
}


# unzip file into new directory with same name
uzd() {
    if [[ $# != 1 ]]; then
        echo "argument missing, abort"
        return 1
    fi
    target="${1%.zip}"
    unzip "$1" -d "${target##*/}"
}


# install .deb files
inst_deb () {
   if [ "$#" -ne 1 ]; then
       echo "err: invalid number of input arguments - expecting one"
       return 1
   elif [ "${1##*.}" != "deb" ]; then
       echo "err: invalid or missing input file extension - expecting '.deb'"
       return 1
   fi
   sudo apt-get install "./${1}"
}

