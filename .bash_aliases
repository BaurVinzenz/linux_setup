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
alias git_s='git status'
alias git_p='git pull'
alias git_l='git log'
alias git_usm='git submodule update --init --recursive'

# branch manager to simplify branch management
function git_bm {
    b=("main")  # main/master
    while IFS= read -r l; do
        if [ "${l:0:1}" = "*" ]; then
            cb="${l:2}"
        elif [ "${l}" != "  main" ]; then  # main/master
            b+=( "${l:2}" )
        fi
    done < <( git branch)
    echo -e "current branch: ${c_br}${cb}"
    for ((i=0; i<${#b[@]}; ++i)); do
        echo -e "${c_none}$(printf "[%02d]" $i) ${c_br}${b[i]}"
    done
    echo -e "${c_none}options: [c] checkout / [d] delete / [e] exit"
    echo -n "enter option followed by branch index: "
    read inp
    opt=${inp:0:1}
    bn=$(sed "s/ //9" <<< ${inp:1})
    case $bn in
        '' | *[!0-9]*)
        echo "$bn is not a number, aborting"
        return
        ;;
    esac
    bn=$(expr "$bn" + 0)
    echo "${bn}"
    case $opt in
        c)  # checkout local branch
            echo "integer?"
            if [ $bn -gt ${#b[@]} ]; then
                echo "branch index out of bounds, aborting"
            else
                echo -e "${c_none}checking out branch ${b[$bn]}${c_none}"
                git checkout ${b[bn]}
            fi
            echo "integer ober"
        ;;
        d)  # delete branch
            if [ $bn -eq 0 ]; then
                echo "main cannot be deleted, aborting"
            elif [ $bn -gt ${#b[@]} ]; then
                echo "branch index out of bounds, aborting"
            else
                echo -e "${c_none}deleting branch ${b[$bn]}${c_none}"
                git branch -d ${b[$bn]}
                es=$?
                if [ $es -eq 1 ]; then
                    echo -n "force deletion (y / n): "
                    read resp
                    if [ "$resp" = "y" ] || [ "$resp" = "Y" ]; then
                        git branch -D ${b[bn]}
                    fi
                fi
            fi
        ;;
        e)
            # user exit
            ;;
        *)
            echo "invalid option69 aborting"
        ;;
    esac
}
    
