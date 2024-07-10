#===============================================================================
# utility aliases and functions
#===============================================================================

alias rmd='rm -r'

function mkcd {
  if [ "$#" -eq 1 ]; then
    mkdir "$1" && cd "$1"
  fi
}
 

#===============================================================================
# git related aliases and functions
#===============================================================================

alias git_b='git branch'
alias git_co='git checkout'
alias git_st='git status'
alias git_p='git pull && git submodule update --init --recursive'

