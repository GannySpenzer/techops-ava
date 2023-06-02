#!/bin/bash

################################################################################
#                               setup.sh                                       #
# Author: Sam Hecht                                                            #
# Date: 5/17/23                                                                #
# Purpose: This is a setup script for quickly boostrapping new devops team     #
#           members with the necessary software, accounts, and keys            #
################################################################################


GITHUB_EMAIL=""
FIRST_NAME=""
LAST_NAME=""
GITHUB_USERNAME=""
FLAGS=""
GPG_KEY_NOT_DELETED=2
SSH_FILE="$HOME/.ssh/operix_github_id_ed25519"



exit_invalid() {
    echo -e "Usage: $0 [options]" 1>&2 
    echo -e "options:" 1>&2 
    echo -e "  [ -a '< Github Username > < Github Email > < First Name > < Last Name >' ]" 1>&2 
    echo -e "\t# Performs all setup (including SSH and GPG Key Generation)" 1>&2 
    echo -e "  [ -s '< Github Email >' ]" 1>&2 
    echo -e "\t# Rotates an SSH Key (deletes old and creates new)" 1>&2 
    echo -e "  [ -g '< Github Email > < First Name > < Last Name >' ]" 1>&2 
    echo -e "\t# Rotates a GPG Key (deletes old and creates new))" 1>&2 

    exit 1
}

handle_command_line() {
    while getopts ":a:s:g:" options; do
        case "${options}" in
            a)
                FLAGS+=a
                local optargArr=()
                read -r -a optargArr -d '' <<< "$OPTARG"
                GITHUB_USERNAME=${optargArr[0]}
                GITHUB_EMAIL=${optargArr[1]}
                FIRST_NAME=${optargArr[2]}
                LAST_NAME=${optargArr[3]}
                extra=${optargArr[4]}
                if [[ "$LAST_NAME" == "" || "$extra" != "" ]]; then
                    echo "Error: -a flag needs 4 arguments" 1>&2
                    exit_invalid
                fi
                ;;
            s)
                FLAGS+=s
                GITHUB_EMAIL=$OPTARG
                if [[ "${OPTNAME}" == ":" ]]; then
                    echo "Error: -s flag needs 1 argument" 1>&2
                    exit_invalid
                fi
                ;;
            g)
                FLAGS+=g
                local optargArr=()
                read -r -a optargArr -d '' <<< "$OPTARG"
                GITHUB_EMAIL=${optargArr[0]}
                FIRST_NAME=${optargArr[1]}
                LAST_NAME=${optargArr[2]}
                extra=${optargArr[3]}
                if [[ "$LAST_NAME" == "" || "$extra" != "" ]]; then
                    echo "Error: -g flag needs 3 arguments" 1>&2
                    exit_invalid
                fi
                ;;
            *)
                echo "Unknown command" 1>&2
                exit_invalid
                ;;
        esac
    done

    if [[ "$FLAGS" == "" ]]; then
        echo "Error: No options supplied, must supply some options" 1>&2
        exit_invalid
    fi

    if [[ "$FLAGS" == *"a"* && "$FLAGS" != "a" ]]; then
        echo "Error: -a argument must be supplied with no other flags (it sets others up)" 1>&2
        exit_invalid
    fi
}


begin_automatic_installs() {

    user_log_message "Beginning Automatic Installations"

    (NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL \
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    >& /dev/null; user_log_message "Installed XCode Command Line Tools and Homebrew";

    echo -e "\neval \"\$(/opt/homebrew/bin/brew shellenv)\"" >> "$HOME/.zprofile";
    eval "$(/opt/homebrew/bin/brew shellenv)"

    brew install --cask 1password >& /dev/null;
    user_log_message "Installed 1Password Desktop";

    brew install --cask 1password-cli >& /dev/null;
    user_log_message "Installed 1Password CLI") &

    ONEPASS_INSTALL_PID=$!
}


finish_automatic_installs() {

cat > "$HOME/__final_installs__.sh" << EOF
#!/bin/bash
echo " Beginning final installations... "

PASSWORD=\$1
GITHUB_USERNAME=\$2
GITHUB_EMAIL=\$3
echo " Recertifying root access:"
echo "\$PASSWORD" | sudo -S echo ""

brew install git >& /dev/null &&
echo " Successfully installed Git " ||
echo " Failed to install Git - rerun 'brew install git'"

brew install gh >& /dev/null &&
echo " Successfully installed Github CLI " ||
echo " Failed to install Github CLI - rerun 'brew install gh'"

git config --global user.name "\$GITHUB_USERNAME";
git config --global user.email "\$GITHUB_EMAIL";

brew install gnupg >& /dev/null &&
echo " Successfully installed GNU Privacy Guard (for GPG Key Generation)" ||
echo " Failed to install GNU Privacy Guard (for GPG Key Generation), rerun 'brew install gnupg'"

brew install --cask google-chrome &> /dev/null &&
echo " Successfully installed Google Chrome " || 
echo " Failed to install Google Chrome - rerun 'brew install --cask google-chrome'"

brew install terraform &> /dev/null &&
echo " Successfully installed Terraform " ||
echo " Failed to install Terraform - rerun 'brew install terraform'"

brew install atmos &> /dev/null &&
echo " Successfully installed Atmos "  ||
echo " Failed to install Atmos - rerun 'brew install atmos'"

brew install --cask docker &> /dev/null &&
echo " Successfully installed Docker Desktop " ||
echo " Failed to install Docker Desktop - rerun 'brew install -cask docker'"

sudo softwareupdate --install-rosetta --agree-to-license >& /dev/null;
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "\$HOME/AWSCLIV2.pkg" &> /dev/null &&
echo "\$PASSWORD" | sudo -S installer -pkg "\$HOME/AWSCLIV2.pkg" -target / &> /dev/null &&
echo " Successfully installed AWS CLI " ||
echo " Failed to install AWS CLI - google how to install AWS CLI for more instructions"

brew install openvpn &> /dev/null &&
brew install --cask openvpn-connect &> /dev/null &&
echo " Successfully installed OpenVPN " || 
echo " Failed to install OpenVPN - rerun 'brew install openvpn' and 'brew install --cask openvpn-connect'"

brew install --cask slack &> /dev/null &&
echo " Successfully installed Slack Desktop " ||
echo " Failed to install Slack Desktop - rerun 'brew install --cask slack'"

brew install act &> /dev/null &&
echo " Successfully installed Github Actions (locally) " ||
echo " Failed to install Github Actions (locally) - rerun 'brew install act'"


echo "\$PASSWORD" | sudo -S echo "";
brew install --cask microsoft-remote-desktop &> /dev/null &&
echo " Successfully installed Microsoft Remote Desktop " ||
echo " Failed to install Microsoft Remote Desktop 'brew install --cask microsoft-remote-desktop'"

echo " Finished all automatic installations "
echo "********************************************************************************"
echo "******************** You may now close this terminal shell *********************"
echo "********************************************************************************"
echo "You may delete this log file with 'rm \$(pwd)/final_installs.txt'"
rm "\$HOME/__final_installs__.sh"

EOF
    chmod +x "$HOME/__final_installs__.sh"
    nohup "$HOME/./__final_installs__.sh" "$PASSWORD" "$GITHUB_USERNAME" "$GITHUB_EMAIL" > final_installs.txt &

}


read_ssh_key_name() {
    echo "Unable to locate SSH Key. Please enter the name\
 of your SSH Key in 1Password:"
    read -r SSH_KEY_NAME
    (PUBLIC_KEY=$(op read "op://Private/$SSH_KEY_NAME/public key" 2> /dev/null) &&
    echo "Success") || read_ssh_key_name
}


get_gpg_key_info() {
    local keyListOutput
    keyListOutput=$(gpg --list-secret-keys --keyid-format=long 2> /dev/null)
    local keyListOutputArr=()
    read -r -a keyListOutputArr -d '' <<< "$keyListOutput"


    # Get the key ID for the GPG Key which has Operix in it
    local count
    count=0
    for word in "${keyListOutputArr[@]}"
    do
        if [[ "$word" == "Operix" ]]; then
            GPG_KEY_ID=${keyListOutputArr[$((count - 12))]:(8)}
            GPG_KEY_FINGERPRINT=${keyListOutputArr[$((count - 7))]}
        fi
        count=$((count + 1))
    done
}


optional_installs() {
    
    user_log_message "Beginning optional installations"
    echo "From now on you will be prompted to determine whether you want to install"
    echo "some software or not. The choice is yours."

    OPTIONAL_SOFTWARE=()

    user_log_message "(Optional) VSCode Installation"
    check_user_decision "Would you like to install VSCode? [y/n]"
    # shellcheck disable=SC2153
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install --cask visual-studio-code --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("VSCode")
    fi


    user_log_message "(Optional) ZSH Installation"
    check_user_decision "Would you like to install ZSH? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install zsh --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("zsh")

    fi


    user_log_message "(Optional) JetBrains Toolbox Installation"
    check_user_decision "Would you like to install JetBrains Toolbox? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install --cask jetbrains-toolbox --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("JetBrains Toolbox")
    fi


    user_log_message "(Optional) iTerm2 Installation"
    check_user_decision "Would you like to install iTerm2? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install --cask iterm2 --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("iTerm2")
    fi


    user_log_message "(Optional) Sublime Text Installation"
    check_user_decision "Would you like to install Sublime Text? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install --cask sublime-text --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("Sublime Text")
    fi


    user_log_message "(Optional) Firefox Installation"
    check_user_decision "Would you like to install Firefox? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        nohup sh -c 'brew install --cask firefox --quiet' >& /dev/null &
        OPTIONAL_SOFTWARE+=("Firefox")
    fi
}


print_summary() {
    user_log_message "Summary"

    if [[ "$FLAGS" == *"a"* ]]; then
        echo "Software installed (or in the process of being installed): "
        echo "XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop,"
        echo "AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, "
        echo "DisplayLink Manager, Github Actions, Microsoft Remote Desktop,"
        echo -n "1Password Desktop & CLI, "
        for software in "${OPTIONAL_SOFTWARE[@]}"
        do
            echo -n "$software, "
        done
        echo -e "and no other software.\n"
        echo "Other items setup:"
        echo "1Password CLI, Homebrew, Github CLI, and"
        echo -e "Github SSH and GPG keys (passphrases stored in 1Password)\n"
        echo "Note:"
        echo "Both the SSH and GPG Keys will need to be updated in 120 days, so on:"
        date -v "+120d"

        user_log_message "Welcome to Operix"

        echo -e "\033[1mPlease do not close this terminal until all software has finished installing\033[0m"
        echo "Running command tail -f final_installs.txt to watch progress of final installs:"
        tail -f final_installs.txt

    elif [[ "$FLAGS" == *"s"* ]]; then
        echo -e "Github SSH key was successfully updated (passphrase stored in 1Password)\n"
        echo "Note:"
        echo "This SSH Key will need to be updated in 120 days, so on:"
        date -v "+120d"
    fi

    if [[ "$FLAGS" == *"g"* ]]; then
        echo -e "\n\nGithub GPG key was successfully updated (passphrase stored in 1Password)\n"
        echo "Note:"
        echo "This GPG Key will need to be updated in 120 days, so on:"
        date -v "+120d"
    fi
}


initial_manual_installs() {

    user_log_message "Welcome to the Setup Script"
    echo "In a moment, you will be asked to enter your password. After this,"
    echo "this script will begin installing software in the background while"
    echo "prompting you to install certain software and configure things in the"
    echo "foreground. Press [Enter/Return] to continue:"
    read -r _



    echo "You will be asked for your computer password once and never again."
    echo -e "Note: \033[1mTry to enter your password right on the first try. If not, this"
    echo -e "program may fail ungracefully...\033[0m"

    # User MUST enter the password right on the first try - otherwise program fails
    # ungracefully
    echo -n "Password:"
    read -rs PASSWORD
    echo ""
    echo "$PASSWORD" | sudo -S echo ""
    echo "Root access granted"

    begin_automatic_installs


    user_log_message "Installing DisplayLink Manager"
    echo "When you press [Enter/Return], a webpage will open. Press \"Download\"."
    echo "Then, accept the terms and you will receive a download file. Open it"
    echo "and follow the instructions to install DisplayLink Manager"
    echo "Note: Password is in clipboard (just paste to paste computer password)"
    echo -n "$PASSWORD" | pbcopy
    read -r _
    browser_open_link "https://www.synaptics.com/products/displaylink-graphics/downloads/macos"
    echo -e "\033[1mMake sure to give DisplayLink Manager Screen Recording Access\033[0m"
    echo "When finished, press [Enter/Return] to continue:"
    read -r _

    user_log_message "Sign into your 1Password Operix Account"
    echo "Waiting for 1Password to install... In the meantime, locate your"
    echo "1Password account details, including your Secret Key."
    wait $ONEPASS_INSTALL_PID
    echo "1Password installed"
    eval "$(/opt/homebrew/bin/brew shellenv)";

    user_log_message "Beginning rest of automatic installs"
    echo "Follow progress with 'tail -f final_installs.txt' in a separate shell"
    finish_automatic_installs

    echo "Please sign into your 1Password account"
    echo "Press [Enter/Return] to open 1Password Desktop"
    read -r _
    open /Applications/1Password.app
    echo "When finished, return to your terminal and press [Enter/Return]:"
    read -r _


    user_log_message "Complete steps 1 and 2 from the link which opens"
    echo -e "Press [Enter/Return] to open the instructions and 1Password Desktop:"
    read -r _
    browser_open_link https://developer.1password.com/docs/cli/app-integration/
    open /Applications/1Password.app
    echo -e "When finished, return to your terminal and press [Enter/Return]:"
    read -r _
    echo -e "When prompted, \"Allow Access\" for 1Password to authorize CLI access"
    op signin
}


delete_ssh_key_github() {

    user_log_message "Deleting old SSH Key"
    echo -e "If you already deleted your SSH Key from Github, or never had one "
    echo -e "in the first place, enter the character: \033[1ma\033[0m"
    echo -e "Otherwise, enter any other letter (or simply press [Enter/Return]) to delete"
    echo -e "your SSH Key from Github"
    local input
    read -r input
    if [[ "$input" == "a" ]]; then
        echo -e "\nSSH Key must be deleted manually. If you already manually deleted the key, you"
        echo -e "may continue as normal. Otherwise, please refer to Readme.md for more info"
        echo -e "on how to delete your SSH Key"
        return 0
    fi
    echo "SSH Key is about to be deleted"


    echo "Authorizing Github CLI scopes"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    gh auth login -p ssh
    gh auth refresh -h github.com -s admin:public_key,admin:ssh_signing_key

    echo "Signing in to 1Password CLI, please allow access"
    op signin


    echo "Attempting to find the SSH Key in 1Password..."
    
    SSH_KEY_NAME=""
    PUBLIC_KEY=""
    { SSH_KEY_NAME="Operix Github SSH Key" &&
    PUBLIC_KEY="$(op read "op://Private/$SSH_KEY_NAME/public key" 2> /dev/null)" &&
    echo "Success"; } || 
    { SSH_KEY_NAME="operix_github_id_ed25519" && 
    PUBLIC_KEY="$(op read "op://Private/$SSH_KEY_NAME/public key" 2> /dev/null)" &&
    echo "Success"; } || 
    read_ssh_key_name
    
    local publicKeyArr
    publicKeyArr=()
    read -r -a publicKeyArr -d '' <<< "${PUBLIC_KEY}"
    PUBLIC_KEY=${publicKeyArr[1]}

    count=0
    local count
    local sshKeyOutput
    local sshKeyOutputArr
    count=0
    sshKeyOutput=$(gh ssh-key list)
    sshKeyOutputArr=()
    read -r -a sshKeyOutputArr -d '' <<< "$sshKeyOutput"
    local sshKeyID
    for word in "${sshKeyOutputArr[@]}"
    do
        # If we find the public key, the id is 2 words to the right
        if [[ "$word" == "$PUBLIC_KEY" ]]; then
            sshKeyID=${sshKeyOutputArr[$((count + 2))]}
        fi
        count=$((count + 1))
    done
    
    rm -f "$SSH_FILE"
    rm -f "$SSH_FILE.pub"
    gh ssh-key delete "$sshKeyID" -y &&
    echo "SSH Key was successfully deleted" ||
    echo "There was an issue deleting your Github SSH Key, please manually delete it on github.com/settings/keys"
}


generate_ssh_key_github() {

    user_log_message "Setting up Github SSH Key w/ 1Password"
    echo "When ready to continue, press [Enter/Return]:"
    read -r _
    
    op item edit "Operix Github SSH Key Passphrase" \
            --vault "Private" \
            --generate-password 2> /dev/null ||
    op item create \
            --category password \
            --title "Operix Github SSH Key Passphrase" \
            --vault "Private" \
            --generate-password

    echo -e "\nCreated new Passphrase for Github SSH Key and stored it in 1Password"
    echo "When ready to continue, press [Enter/Return]"
    read -r _
    
    ssh-keygen -t ed25519 -C "$GITHUB_EMAIL" \
    -N "$(op read "op://Private/Operix Github SSH Key Passphrase/password")" \
    -f "$SSH_FILE"
    
    op read "op://Private/Operix Github SSH Key Passphrase/password" | pbcopy
    echo "When prompted for the passphrase, simply paste"
    eval "$(ssh-agent -s)" > /dev/null
    if [[ "$FLAGS" == *"a"* ]]; then
        echo -e "Host github.com \n  AddKeysToAgent yes\n  UseKeychain yes\n\
  IdentityFile $SSH_FILE" >> "$HOME/.ssh/config"
    fi
    ssh-add --apple-use-keychain "$SSH_FILE"
    

    if [[ "$FLAGS" == *"a"* ]]; then
        echo -e "\n\nFollow the directions in the link which opens to import an SSH Key to 1Password"
        echo -e "1) Import ${SSH_FILE:(-24):(24)} into private key \033[1m(without .pub)\033[0m"
        echo -e "2) When prompted for the passphrase, simply paste"
        echo -e "3) \033[1mPlease name the key 'Operix Github SSH Key' in 1Password\033[0m"
        echo "Press [Enter/Return] to open link to see full instructions:"
        read -r _
        browser_open_link "https://developer.1password.com/docs/ssh/manage-k\
eys/?utm_source=google&utm_medium=cpc&utm_campaign=18388341772&utm_content=&u\
tm_term=&gclid=Cj0KCQjwmZejBhC_ARIsAGhCqnee_pNsWDWYhk1LVdXB9PCPnEZ_LF0OIY0iue\
_ZgV9DZtSHml0L3kAaAp5JEALw_wcB&gclsrc=aw.ds#import-an-ssh-key"
        open /Applications/1Password.app
        echo "When finished, press [Enter/Return] to continue:"
        read -r _

    else
        echo -e "\n\nFollow the directions on 1Password Desktop to update your SSH Key in 1Password"
        echo -e "\nWhen prompted for the passphrase, simply paste"
        echo -e "Open your \033[1m$SSH_KEY_NAME\033[0m item in 1Password"
        echo "Click edit, then 'Replace Private Key', then 'Import a Key File' and select"
        echo -e "${SSH_FILE:(-24):(24)} \033[1m(without .pub)\033[0m"
        echo -e "Press [Enter/Return] to open 1Password Desktop"
        read -r _
        open /Applications/1Password.app
        echo "When finished, press [Enter/Return] to continue:"
        read -r _
    fi

    if [[ "$FLAGS" == *"a"* ]]; then 
        echo -e "\n\nAdding SSH Key to Github "
        echo "Press [Enter/Return] to continue:"
        read -r _
        echo "1) Select 'Github.com'"
        echo "2) Select $SSH_FILE.pub"
        echo "3) Name your key"
        echo "4) Authenticate by logging in with a web browser"
        gh auth login -p ssh
        gh config set -h github.com git_protocol ssh
        echo "When finished, return to the terminal and press [Enter/Return]:"
        read -r _
    elif [[ "$FLAGS" == *"s"* ]]; then
        echo -n "Enter a name for your SSH Key on Github: "
        local github_ssh_key_name
        read -r github_ssh_key_name
        gh ssh-key add "$SSH_FILE.pub" -t "$github_ssh_key_name" --type authentication
    fi

    echo "Now, configure SSO for new SSH Key on Github.com"
    echo "Press [Enter/Return] to open a link to Configure SSO w/ Operix on Github.com"
    read -r _
    browser_open_link https://github.com/settings/keys
    echo "Press [Enter/Return] when finished"
    read -r _
    user_log_message "Finished setting up Github SSH Key"
    
}


delete_gpg_key_github() {

    user_log_message "Deleting old GPG Key"
    echo -e "If you already deleted your GPG Key from Github, or never had one"
    echo -e "in the first place enter the character: \033[1ma\033[0m"
    echo -e "Otherwise, enter any other letter (or simply press [Enter/Return]) to delete"
    echo -e "your GPG Key from Github"
    local input
    read -r input
    if [[ "$input" == "a" ]]; then
        echo "GPG Key has already been deleted, moving on to GPG Key creation"
        return $GPG_KEY_NOT_DELETED
    fi
    echo "GPG Key is about to be deleted"

    get_gpg_key_info
    gpg --batch --yes --delete-secret-key "$GPG_KEY_FINGERPRINT" ||
    (echo "Failed to delete GPG Key - was it not created with this script in the" &&
    echo "1st place? Please manually delete your GPG Key from your computer")
    echo "Authorizing Github CLI scopes"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    gh auth login -p ssh
    gh auth refresh -h github.com -s admin:public_key,admin:gpg_key
    gh gpg-key delete "$GPG_KEY_ID" ||
    (echo "Failed to delete GPG Key from Github - was it not created with this script" &&
    echo "in the 1st place? Please manually delete your GPG Key from Github")

}


generate_gpg_key() {

    user_log_message "Setting up Github GPG Key w/ 1Password"
    echo "When ready to continue, press [Enter/Return]:"
    read -r _
    
    op item edit "Operix Github GPG Key Passphrase" \
            --vault "Private" \
            --generate-password 2> /dev/null ||
    op item create \
            --category password \
            --title "Operix Github GPG Key Passphrase" \
            --vault "Private" \
            --generate-password

    echo "Created new Passphrase for Github GPG Key and stored it in 1Password"

    user_log_message "Generating GPG Key"
    echo "To increase entropy, move the mouse when you press [Enter/Return]:"
    read -r _

    cat > "$HOME/__gpg_config__.txt" << EOF
        Key-Type: RSA
        Key-Length: 4096
        Name-Real: $FIRST_NAME $LAST_NAME
        Name-Comment: $FIRST_NAME $LAST_NAME's Operix GPG key
        Name-Email: $GITHUB_EMAIL
        Expire-Date: 120
        Passphrase: $(op read "op://Private/Operix Github GPG Key Passphrase/password")
        %commit
EOF

    eval "$(/opt/homebrew/bin/brew shellenv)";
    gpg -q --batch --generate-key "$HOME/__gpg_config__.txt"
    rm "$HOME/__gpg_config__.txt"

    user_log_message "Uploading GPG Key to Github"
    echo -n "Enter a title for your Github GPG Key: " 
    local gpg_title
    read -r gpg_title

    get_gpg_key_info

    gpg --armor -o "$HOME/__gpg_exported__.txt" --export "$GPG_KEY_ID" 2>&1 /dev/null

    if [[ "$FLAGS" == *"a"* || "$DELETED_GPG_KEY" == "$GPG_KEY_NOT_DELETED" ]]; then
        gh auth refresh -h github.com -s admin:public_key,admin:gpg_key
    fi
    gh gpg-key add "$HOME/__gpg_exported__.txt" -t "$gpg_title"
    rm "$HOME/__gpg_exported__.txt"

    git config --global commit.gpgsign true
    git config --global user.signingkey "$GPG_KEY_ID"

}


main() {

    source "./utilities.sh"

    handle_command_line "$@"

    if [[ "$FLAGS" == *"a"* ]]; then 
        initial_manual_installs
    fi

    if [[ "$FLAGS" == *"s"* ]]; then
        delete_ssh_key_github
    fi

    if [[ "$FLAGS" == *"a"* || "$FLAGS" == *"s"* ]]; then
        generate_ssh_key_github
    fi

    if [[ "$FLAGS" == *"g"* ]]; then
        delete_gpg_key_github
        DELETED_GPG_KEY=$?
    fi

    if [[ "$FLAGS" == *"a"* || "$FLAGS" == *"g"* ]]; then
        generate_gpg_key
    fi

    if [[ "$FLAGS" == *"a"* ]]; then
        optional_installs
    fi
    
    print_summary
}

main "$@"
