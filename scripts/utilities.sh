#!/usr/bin/env bash
set -o nounset
set -o errexit
set -o pipefail
TERMINAL_WIDTH=80


print_stars() {
    if [[ $# == 0 ]]; then
        for (( i=1; i <= TERMINAL_WIDTH; i++ )) do echo -n "*"; done
        echo
        return 0
    fi
    local length_of_str=${#1}
    # Add_pad is set to 1 if the length of the str is odd for formatting
    local add_pad=0
    if [[ $((length_of_str % 2)) == 1 ]]; then
        add_pad=1
    fi
    local left_pad=$(( ((TERMINAL_WIDTH - length_of_str) / 2) - 1))
    for (( i=1; i <= left_pad; i++ )) do echo -n "*"; done
    echo -n " $1 "
    for (( i=1; i <= (left_pad + add_pad); i++ )) do echo -n "*"; done
    echo -ne "\n"
}

user_log_message() {
    echo -e "\n"
    print_stars
    print_stars "$1"
    print_stars
    echo -e "\n"
}

check_user_decision() {
    local prompt=$1
    echo "$prompt"
    export INPUT
    read -r INPUT
    while [[ "$INPUT" != "n"  &&  "$INPUT" != "y" ]]; do
        echo "Error: expected [y/n] but got $INPUT. Please enter [y/n]"
        echo "$prompt"
        read -r INPUT
    done
}

browser_open_link() {
    open /Applications/Google\ Chrome.app >& /dev/null || open /Applications/Safari.app
    open -a "Google Chrome" -u "$1" >& /dev/null || open -a "Safari" -u "$1"
}
