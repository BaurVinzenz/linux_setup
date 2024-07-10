# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

#===============================================================================
# shell options 
#===============================================================================

shopt -s checkwinsize  # adapt lines and columns to window size
shopt -s histappend    # append to the history file, don't overwrite it
#set -o vi             # allow vim commands on command line


#===============================================================================
# history settings
#===============================================================================

HISTTIMEFORMAT="%F %T"  # add date and time formatting to history
HISTCONTROL=ignoreboth  # ignore duplicate commands
HISTSIZE=1000
HISTFILESIZE=2000


#===============================================================================
# general settings
#===============================================================================

# color variables
c_none='\033[0m'    # no color - standard
c_usrh='\033[32m'   # green    - user and hostname
c_dir='\033[36m'    # cyan     - directories
c_br='\033[90m'     # gray     - branches

# helper function for shell promt
parse_git_br() {
    git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/[\1]/'
}

# set shell promt
export PS1="\[${c_usrh}\]\u@\h ${c_dir}\w ${c_br}\$(parse_git_br)${c_none}$ "

# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# adapt ls colors
LS_COLORS="${LS_COLORS}:di=01;95:*.c=01;96:*.h=01;96:*.cpp=01;96:*.hpp=01;96"

# enable programmable completion features
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi


#===============================================================================
# aliases, variables and functions
#===============================================================================

# basic aliases
alias ls='ls --color=auto'
alias la='ls -A'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# include aliases from external file
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

