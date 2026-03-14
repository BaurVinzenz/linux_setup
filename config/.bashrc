# debug option
export DEV_DEBUG=${DEV_DEBUG:-false}

# if not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac


#===============================================================================
# shell options 
#===============================================================================

shopt -s checkwinsize  # adapt lines and columns to window size
shopt -s histappend    # append to the history file, don't overwrite it
shopt -s extglob       # enable extended globbing (needed for lh alias)
set -o vi              # allow vim commands on command line

# Preferred editor for local and remote sessions
export EDITOR='vim'
export VISUAL='vim'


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

c_none='\033[0m'    # no color - standard
c_usrh='\033[32m'   # green    - user and hostname
c_dir='\033[36m'    # cyan     - directories
c_br='\033[90m'     # gray     - branches

export TERM=xterm-256color


# helper function for shell prompt
parse_git_br() {
    git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/[\1]/'
}

# set shell prompt
export PS1="\[${c_usrh}\]\u@\h ${c_dir}\w ${c_br}\$(parse_git_br)${c_none}\n$ "

# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'


#===============================================================================
# configure ls colors
#===============================================================================

# modifiers: 0=default, 1=bold, 4=underlined, 5=flashing text, 7=reverse field
# fg colors: 31=red, 32=green, 33=orange, 34=blue, 35=purple, 36=cyan, 37=gray,
#            90=dark gray, 91=light red, 92=light green, 93=yellow,
#            94=light blue, 95=light purple, 96=turquoise
# bg colors: 40=black, 41=red, 42=green, 43=orange, 44=blue, 45=purple, 46=cyan,
#            47=gray, 100=dark gray, 101=light red, 102=light green, 103=yellow,
#            104=light blue, 105=light purple, 106=turquoise
LS_COLORS="${LS_COLORS}:di=01;90:*.c=00;31:*.h=00;31:*.cpp=00;31:*.hpp=00;31:*.py=00;94"
export LS_COLORS


# enable programmable completion features
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi


#===============================================================================
# aliases
#===============================================================================

alias ls='ls --color=always'        # list with color coding
alias la='ls -A'                    # list all
alias ld='ls -d */ -1'              # list directories - one per line
alias lf='ls -p -1 | grep -v "/$"'  # list files - one per line
alias lh='ls -d .!(|.) -1'          # list hidden files - one per line
alias ll='ls -AlF'                  # list (almost) all in long format with indicator

alias grep='grep --color=always'    # global regular expression print with color coding
alias gi='grep -i'                  # grep ignore case

alias fm='nnn -eH'

# safe geany function to handle hidden files and background
ge() {
    geany "$@" &
}

#===============================================================================
# includes
#===============================================================================

# include private bashrc
if [ -f "$HOME"/.bashrc_private ]; then
    . "$HOME"/.bashrc_private
    [ "$DEV_DEBUG" = true ] && echo -e "\e[2m[BASHRC] sourced .bashrc_private successfully\e[0m"
else
    [ "$DEV_DEBUG" = true ] && echo -e "\e[31m[BASHRC] err: .bashrc_private config not found\e[0m"
fi
