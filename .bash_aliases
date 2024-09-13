#===============================================================================
# utility aliases and functions
#===============================================================================

alias rmd='rm -r'

function mkcd {
    if [ "$#" -eq 1 ]; then
        mkdir "$1" && cd "$1"
    fi
}

unzd() {
    if [[ $# != 1 ]]; then
        echo "argument missing"
        return 1
    fi
    target="${1%.zip}"
    unzip "$1" -d "${target##*/}"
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
    while : ; do  # allow multiple deletions
        # read branches
        b=()
        while IFS= read -r l; do
            if [ "${l:0:1}" = "*" ]; then
                cb="${l:2}"
            elif [ "${l}" = "  main" ]; then
                b=("main" "${b[@]}") 
            else
                b+=( "${l:2}" )
            fi
        done < <( git branch)
        echo -e "${c_none}current branch: ${c_br}${cb}"
        
        if [ -z "$b" ]; then
            echo -e "${c_none}no other local branches, aborting"
            return
        fi 
        
        # print branches with indexes
        for ((i=0; i<${#b[@]}; ++i)); do
            echo -e "${c_none}$(printf "[%02d]" $i) ${c_br}${b[i]}"
        done
        echo -e "${c_none}options: [c] checkout / [d] delete / [e] exit"
        echo -n "enter option followed by branch index: "
        read inp
    
        # read and process user input
        opt=${inp:0:1}
        bn=$(sed "s/ //g" <<< ${inp:1})
        if [ "$opt" = "e" ]; then
            echo "exit"
            return            
        else
            case $bn in
                '' | *[!0-9]*)
                echo -e "${c_none}$bn is not a number, aborting"
                return
                ;;
            esac
            bn=$(expr "$bn" + 0)
        fi

        # perform requested action
        case $opt in
            c)  # checkout local branch
                if [ $bn -gt ${#b[@]} ]; then
                    echo -e "${c_none}branch index out of bounds, aborting"
                else
                    echo -e "${c_none}checking out branch ${b[$bn]}${c_none}"
                    git checkout ${b[bn]}
                fi
                break
                ;;
    
            d)  # delete branch
                if [ "${b[$bn]}" = "main" ]; then
                    echo -e "${c_none}main cannot be deleted, aborting"
                    break
                elif [ $bn -gt ${#b[@]} ]; then
                    echo -e "${c_none}branch index out of bounds, aborting"
                    break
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
                echo ""
                ;;
    
            *)
                echo -e "${c_none}input ${bn} is not a valid option, aborting"
                break
            ;;
        esac
    done
}
    
