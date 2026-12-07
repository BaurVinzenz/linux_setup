# shellcheck shell=bash
# debug option
export DEV_DEBUG=${DEV_DEBUG:-false}

# guard: if not running interactively, don't execute further (prevents errors in scp/rsync)
case $- in
    *i*) ;;
      *) return;;
esac


# --- shell options ------------------------------------------------------------

shopt -s checkwinsize  # adapt lines and columns to window size
shopt -s histappend    # append to the history file, don't overwrite it
shopt -s extglob       # enable extended globbing (needed for lh alias)
shopt -s autocd        # remove need to use 'cd'
shopt -s cdspell       # ignore minor spelling mismatches

# preferred editor and pager for local and remote sessions
export PAGER="less"
export LESSOPEN="| /usr/share/source-highlight/src-hilite-lesspipe.sh %s"
export LESS=' -R '
export EDITOR='vim'
export VISUAL='vim'


# --- history settings ---------------------------------------------------------

HISTTIMEFORMAT="%F %T " # add date and time formatting to history
HISTCONTROL=ignoreboth  # ignore duplicate commands
HISTSIZE=10000
HISTFILESIZE=20000


# --- general settings ---------------------------------------------------------

# note: \[ \] are necessary for PS1 color codes to prevent line wrap glitches
c_none='\[\033[0m\]'    # no color - standard
c_usrh='\[\033[32m\]'   # green    - user and hostname
c_dir='\[\033[36m\]'    # cyan     - directories
c_br='\[\033[90m\]'     # gray     - branches

# a plain xterm announces only 8 colors, the vim colors need 256
# note: other values (tmux, screen, linux console) are left untouched
case "$TERM" in
    xterm|xterm-color) export TERM=xterm-256color ;;
esac

# helper function for shell prompt
parse_git_br() {
    local branch=$(git branch --show-current 2>/dev/null)
    [ -n "$branch" ] && echo "[$branch]"
}

# set shell prompt
export PS1="${c_usrh}\u@\h ${c_dir}\w ${c_br}\$(parse_git_br)${c_none}\n$ "

# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'


# --- configure ls colors ------------------------------------------------------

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


# --- aliases ------------------------------------------------------------------

# ls (list)
alias ls='ls --color=auto'    # enable color coding
alias la='ls -A'              # all
alias ld='ls -d */ -1'        # directories - one per line
alias lf='ls -p | grep -v /'  # files - one per line
alias lh='ls -d .!(|.) -1'    # hidden files - one per line
alias ll='ls -AlFh'           # (almost) all in long format with indicator and human readable

# grep (global regular expression print)
alias grep='grep --color=auto'  # enable color coding
alias gi='grep -i'              # ignore case

# nnn (file manager) - change dir on exit to current dir
# note: use Ctrl+G to exit and stay in the directory
fm() {
    if ! command -v nnn >/dev/null 2>&1; then
        echo 'nnn not installed (sudo apt-get install nnn)'
        return 1
    fi

    # use a temporary file to store the exit path
    export NNN_TMPFILE="/tmp/nnn_lastd"

    # -e: open files in default text editor (vim)
    # -H: show hidden files
    command nnn -eH "$@"

    # if the temporary file exists, source it to execute the 'cd' command
    if [ -f "$NNN_TMPFILE" ]; then
        . "$NNN_TMPFILE"
        rm -f "$NNN_TMPFILE"
    fi
}

# file explorer (default graphical) - open in background
# note: opens the current dir if no path is given
fe() {
    if ! command -v xdg-open >/dev/null 2>&1; then
        echo 'xdg-open not installed (sudo apt-get install xdg-utils)'
        return 1
    fi

    xdg-open "${1:-.}" >/dev/null 2>&1 &
}


# flameshot (screenshot tool) - start the capture gui
fs() {
    if ! command -v flameshot >/dev/null 2>&1; then
        echo 'flameshot not installed (sudo apt-get install flameshot)'
        return 1
    fi

    flameshot gui >/dev/null 2>&1 &
}

# vscode - open in background and suppress terminal messages
# note: opens the current dir if no path is given
vsc() {
    if ! command -v code >/dev/null 2>&1; then
        echo 'vscode not installed (see https://code.visualstudio.com/docs/setup/linux)'
        return 1
    fi

    code "${1:-.}" >/dev/null 2>&1 &
}

# tree (visualize underlying dir and file structure)
alias t='tree -I ".git" -C -L 2'      # quick overview (2 levels)
alias ta='tree -a -I ".git" -C -L 3'  # deep dive (3 levels) including hidden files


# --- includes -----------------------------------------------------------------

# include private bashrc
if [ -f "$HOME"/.bashrc_private ]; then
    . "$HOME"/.bashrc_private
    [ "$DEV_DEBUG" = true ] && echo -e "\e[2m[BASHRC] sourced .bashrc_private successfully\e[0m"
else
    [ "$DEV_DEBUG" = true ] && echo -e "\e[31m[BASHRC] err: .bashrc_private config not found\e[0m"
fi
