#!/usr/bin/env bash
set -o nounset
set -o errexit
set -o pipefail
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
SSH_FILE="$HOME/.ssh/operix_github_id_ed25519"
ONE_PASSWORD_PATH="/Applications/1Password.app"
ESC="\033"

exit_invalid() {
    echo -e "Usage: $0 [options]" 1>&2 
    echo -e "options:" 1>&2 
    echo -e "  [ -a '<Github Username> <Github Email> <First Name> <Last Name>' ]" 1>&2 
    echo -e "\t# Performs all setup (including SSH and GPG Key Generation)" 1>&2 
    echo -e "  [ -r <Github Email> ]" 1>&2 
    echo -e "\t# Rotates GPG key" 1>&2 
    echo -e "  [ -g <Github Email> ]" 1>&2 
    echo -e "\t# Rotates SSH and GPG Keys" 1>&2
    echo -e "  [ -c ]" 1>&2 
    echo -e "\t# Clones all visible ifscore repos to your local computer" 1>&2
    exit 1
}

handle_command_line() {
    while getopts ":a:r:g:c" options; do
        case "${options}" in
            a)
                FLAGS+=a
                local optargArr=()
                IFS=';' read -r -a optargArr <<< "$(echo "$OPTARG" | tr ' ' ';' | sed 's+$;++g')"
                if [[ ${#optargArr[@]} -ne 4 ]]; then
                    echo "Error: -a flag needs 4 arguments" 1>&2
                    exit_invalid
                fi
                GITHUB_USERNAME=${optargArr[0]}
                GITHUB_EMAIL=${optargArr[1]}
                FIRST_NAME=${optargArr[2]}
                LAST_NAME=${optargArr[3]}
                ;;
            r)
                FLAGS+=r
                GITHUB_EMAIL=$OPTARG
                if [[ "$OPTARG" == *" "* || "$OPTARG" == "" ]]; then
                    echo "Error: -r flag needs 1 argument" 1>&2
                    exit_invalid
                fi
                ;;
            g)
                FLAGS+=g
                GITHUB_EMAIL=$OPTARG
                if [[ "$OPTARG" == *" "* || "$OPTARG" == "" ]]; then
                    echo "Error: -g flag needs 1 argument" 1>&2
                    exit_invalid
                fi
                ;;
            c)
                FLAGS+=c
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

clone_repos() {
    if ! gh --version >& /dev/null; then
        echo "Error: Github CLI may not be installed. Please install Github CLI with"
        echo "'brew install gh'";
        exit_invalid
    fi
    # Read all visibile repos in the ifscore org into an array
    gh auth status > /dev/null || exit_invalid
    echo "Please reauthenticate with Github.com"
    gh auth refresh --scopes read:org
    user_log_message "Cloning all visible repos to location: $HOME/code/operix/<repo>"
    IFS=';' read -r -a REPO_ARR <<< "$(gh repo list ifscore --json name -q '.[].name' | tr '\n' ';' | sed 's+;$++g')"
    mkdir -p "$HOME/code/operix"
    if [[ ${#REPO_ARR[@]} -ne 0 ]]; then
        for repo in "${REPO_ARR[@]}"
        do
            echo " - Cloning $repo"
            gh repo clone "ifscore/$repo" "$HOME/code/operix/$repo" 2> /dev/null ||
            echo "   - Error: Unable to clone. $HOME/code/operix/$repo folder already exists" 1>&2

        done
    fi
    user_log_message "Finished cloning all visible repos"
}

begin_automatic_installs() {

    user_log_message "Beginning Automatic Installations"

    (_="$(NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL \
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    >& /dev/null)"; user_log_message "Installed XCode Command Line Tools and Homebrew";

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
#!/usr/bin/env bash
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
touch "\$HOME/.zshrc"
echo -e "\nGPG_TTY=\\\$(tty)\nexport GPG_TTY" >> "\$HOME/.zshrc"

brew install gnupg >& /dev/null &&
echo " Successfully installed GNU Privacy Guard (for GPG Key Generation)" ||
echo " Failed to install GNU Privacy Guard (for GPG Key Generation), rerun 'brew install gnupg'"

brew install pinentry-mac >& /dev/null &&
echo " Successfully installed pinentry-mac (for GPG passphrase keychain storage)" ||
echo " Failed to install pinentry-mac (for GPG passphrase keychain storage), rerun 'brew install pinentry-mac'"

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
    { PUBLIC_KEY=$(op read "op://Private/$SSH_KEY_NAME/public key" 2> /dev/null) &&
    echo "Success" 
    } || read_ssh_key_name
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
        echo "Installing..."
        brew install --cask visual-studio-code >& /dev/null
        mkdir -p "$HOME/Library/Application Support/Code/User"
        echo -e "{\n    \"git.enableCommitSigning\": true\n}" >> "$HOME/Library/Application Support/Code/User/settings.json"
        OPTIONAL_SOFTWARE+=("VSCode")
        echo "Installed"
    fi


    user_log_message "(Optional) ZSH Installation"
    check_user_decision "Would you like to install ZSH? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        echo "Installing..."
        brew install zsh >& /dev/null
        OPTIONAL_SOFTWARE+=("zsh")
        echo "Installed"
    fi


    user_log_message "(Optional) JetBrains Toolbox Installation"
    check_user_decision "Would you like to install JetBrains Toolbox? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        echo "Installing..."
        brew install --cask jetbrains-toolbox >& /dev/null
        OPTIONAL_SOFTWARE+=("JetBrains Toolbox")
        echo "Installed"
    fi


    user_log_message "(Optional) iTerm2 Installation"
    check_user_decision "Would you like to install iTerm2? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        echo "Installing..."
        brew install --cask iterm2 >& /dev/null
        OPTIONAL_SOFTWARE+=("iTerm2")
        echo "Installed"
    fi


    user_log_message "(Optional) Sublime Text Installation"
    check_user_decision "Would you like to install Sublime Text? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        echo "Installing..."
        brew install --cask sublime-text >& /dev/null
        OPTIONAL_SOFTWARE+=("Sublime Text")
        echo "Installed"
    fi


    user_log_message "(Optional) Firefox Installation"
    check_user_decision "Would you like to install Firefox? [y/n]"
    if [[ "$INPUT" == "y" ]]; then
        echo "Installing..."
        brew install --cask firefox >& /dev/null
        OPTIONAL_SOFTWARE+=("Firefox")
        echo "Installed"
    fi
}


print_summary() {
    user_log_message "Summary"

    if [[ "$FLAGS" == *"a"* ]]; then
        echo "Software installed (or in the process of being installed): "
        echo "XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop,"
        echo "AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, "
        echo "DisplayLink Manager, Github Actions, Microsoft Remote Desktop,"
        echo -n "1Password Desktop & CLI, Pinentry-Mac, "
        if [[ ${#OPTIONAL_SOFTWARE[@]} -gt 0 ]]; then
            for software in "${OPTIONAL_SOFTWARE[@]}"
            do
                echo -n "$software, "
            done
        fi
        echo -e "and no other software.\n"
        echo "Other items setup:"
        echo "1Password CLI, Homebrew, Github CLI, and"
        echo -e "Github SSH and GPG keys (passphrases stored in 1Password)\n"
        echo "Note:"
        echo "Both the SSH and GPG Keys will need to be updated in 120 days, so on:"
        date -v "+120d"

        user_log_message "Welcome to Operix"

        echo -e "${ESC}[1mPlease do not close this terminal until all software has finished installing${ESC}[0m"
        echo "Running command tail -f final_installs.txt to watch progress of final installs:"
        tail -f final_installs.txt

    elif [[ "$FLAGS" == *"r"* ]]; then
        echo -e "Github SSH key was successfully updated (new passphrase stored in 1Password)\n"
        echo "Note:"
        echo "This SSH Key will need to be updated in 120 days, so on:"
        date -v "+120d"
        echo ""
        echo -e "\n\nGithub GPG key was successfully updated (new passphrase stored in 1Password)\n"
        echo "Note:"
        echo "This GPG Key will need to be updated in 120 days, so on:"
        date -v "+120d"
    elif [[ "$FLAGS" == *"c"* ]]; then
        echo "All visible ifscore repos were cloned to $HOME/code/operix/<repo>"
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
    echo -e "Note: ${ESC}[1mTry to enter your password right on the first try. If not, this"
    echo -e "program may fail ungracefully...${ESC}[0m"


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
    echo -e "${ESC}[1mMake sure to give DisplayLink Manager Screen Recording Access${ESC}[0m"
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
    open "$ONE_PASSWORD_PATH"
    echo "When finished, return to your terminal and press [Enter/Return]:"
    read -r _


    user_log_message "Complete step 1 to configure 1Password CLI from the link which opens"
    echo -e "Press [Enter/Return] to open the instructions and 1Password Desktop:"
    read -r _
    browser_open_link https://developer.1password.com/docs/cli/app-integration/
    open "$ONE_PASSWORD_PATH"
    echo -e "When finished, return to your terminal and press [Enter/Return]:"
    read -r _
    echo -e "When prompted, \"Allow Access\" for 1Password to authorize CLI access"
    eval "$(op signin)"
}


delete_ssh_key_github() {

    user_log_message "Deleting old SSH Key"
    echo -e "If you already deleted your SSH Key from Github, or never had one "
    echo -e "in the first place, enter the phrase: ${ESC}[1mDELETED${ESC}[0m"
    echo -e "Otherwise, enter any other letter (or simply press [Enter/Return]) to delete"
    echo -e "your SSH Key from Github"
    local input
    read -r input
    if [[ "$input" == "DELETED" ]]; then
        echo -e "\nSSH Key must be deleted manually. If you already manually deleted the key, you"
        echo -e "may continue as normal. Otherwise, please refer to README.md for more info"
        echo -e "on how to delete your SSH Key"
        return 0
    fi
    echo "SSH Key is about to be deleted"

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
    IFS=';' read -r -a publicKeyArr <<< "$(echo "$PUBLIC_KEY" | tr ' ' ';' | sed 's+;$++g')"
    PUBLIC_KEY=${publicKeyArr[1]}
    
    local count
    local sshKeyOutput
    local sshKeyOutputArr
    count=0
    sshKeyOutput=$(gh ssh-key list)
    sshKeyOutputArr=()
    IFS=';' read -r -a sshKeyOutputArr <<< "$(echo "$sshKeyOutput" | tr ' ' ';' | tr '\n' ';' | tr '\t' ';' | sed 's+;$++g')"
    local sshKeyID
    for word in "${sshKeyOutputArr[@]}"
    do
        # If we find the public key, the id is 2 words to the right
        if [[ "$word" == "$PUBLIC_KEY" ]]; then
            sshKeyID=${sshKeyOutputArr[$((count + 2))]}
        fi
        count=$((count + 1))
    done
    
    local ssh_file_to_remove
    if [[ -f $SSH_FILE ]]; then
        ssh_file_to_remove="$SSH_FILE"
    else
        while [[ ! -f "$ssh_file_to_remove" ]];
        do
            echo "Couldn't find existing ssh key file."
            echo -e "Please enter the name of your SSH key file (${ESC}[1mwithout .pub${ESC}[0m). Options are listed:"
            # List all private key files with ed25519 in it
            find "$HOME/.ssh" -name "*ed25519*" | sed 's+.pub++' | sort | uniq    
            read -r ssh_file_to_remove
        done
    fi

    mv "$ssh_file_to_remove" "$(dirname "$ssh_file_to_remove")/OLD-$(basename "$ssh_file_to_remove")-$(date "+%m-%d-%y")"
    mv "$ssh_file_to_remove.pub" "$(dirname "$ssh_file_to_remove")/OLD-$(basename "$ssh_file_to_remove")-$(date "+%m-%d-%y").pub"
    echo "$ssh_file_to_remove(.pub) was renamed to $(dirname "$ssh_file_to_remove")/OLD-$(basename "$ssh_file_to_remove")-$(date "+%m-%d-%y")(.pub)"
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
    if ! grep -q "Host github.com" "$HOME/.ssh/config" 2> /dev/null; then
        echo -e "Host github.com \n  AddKeysToAgent yes\n  UseKeychain yes\n\
  IdentityFile $SSH_FILE" >> "$HOME/.ssh/config"
    # Replace the IdentityHost line in ~/.ssh/config with the correct filename
    else
        local line_num
        local text_to_insert
        line_num=$(grep -in -A 5 "Host github.com" ~/.ssh/config | grep IdentityFile | sed -r 's/^[^0-9]*([0-9]+).*$/\1/')
        text_to_insert="  IdentityFile $SSH_FILE"
        sed "${line_num}s+.*+${text_to_insert}+g" ~/.ssh/config > test.out && mv test.out ~/.ssh/config
    fi

    ssh-add --apple-use-keychain "$SSH_FILE"
    check_user_decision "Do you currently have an SSH Key item stored in 1Password? [y/n]"

    if [[ "$INPUT" == "n" ]]; then
        echo -e "\n\nFollow the directions in the link which opens to import an SSH Key to 1Password"
        echo -e "1) Import ${SSH_FILE:(-24):(24)} into private key ${ESC}[1m(without .pub)${ESC}[0m"
        echo -e "2) When prompted for the passphrase, simply paste"
        echo -e "3) ${ESC}[1mPlease name the key 'Operix Github SSH Key' in 1Password${ESC}[0m"
        echo "Press [Enter/Return] to open link to see full instructions:"
        read -r _
        browser_open_link "https://developer.1password.com/docs/ssh/manage-k\
eys/?utm_source=google&utm_medium=cpc&utm_campaign=18388341772&utm_content=&u\
tm_term=&gclid=Cj0KCQjwmZejBhC_ARIsAGhCqnee_pNsWDWYhk1LVdXB9PCPnEZ_LF0OIY0iue\
_ZgV9DZtSHml0L3kAaAp5JEALw_wcB&gclsrc=aw.ds#import-an-ssh-key"
        open "$ONE_PASSWORD_PATH"
        echo "When finished, press [Enter/Return] to continue:"
        read -r _

    else
        echo -e "\n\nFollow the directions on 1Password Desktop to update your SSH Key in 1Password"
        echo -e "\nWhen prompted for the passphrase, simply paste"
        echo -e "Open your SSH Key item in 1Password"
        echo -e "Click edit, then 'Replace Private Key', then 'Import a Key File' and select"
        echo -e "${SSH_FILE:(-24):(24)} ${ESC}[1m(without .pub)${ESC}[0m"
        echo -e "Press [Enter/Return] to open 1Password Desktop"
        read -r _
        open "$ONE_PASSWORD_PATH"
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
        gh auth login -p ssh -h github.com -s admin:public_key,admin:ssh_signing_key,admin:gpg_key -w
        gh config set -h github.com git_protocol ssh
        echo "When finished, return to the terminal and press [Enter/Return]:"
        read -r _
    elif [[ "$FLAGS" == *"r"* ]]; then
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

renew_gpg_key_github() {

    user_log_message "Renewing expired GPG Key"
    pinentry_bin_path=""

    if which pinetry-mac == ""; then
        echo "pinentry-mac not found.  Installing..."
        brew install pinentry-mac
        which pinentry
        
    fi
    pinentry_bin_path=$(which pinentry-mac)
    
    if ! grep -q "pinentry-program $pinentry_bin_path" "$HOME/.gnupg/gpg-agent.conf" 2> /dev/null; then
        echo "pinentry-program $pinentry_bin_path" >> "$HOME/.gnupg/gpg-agent.conf"
        gpg-connect-agent reloadagent /bye >& /dev/null
        gpgconf --kill gpg-agent
    fi


    if ! grep -q "export GPG_TTY" "$HOME/.zshrc"; then
        if ! grep -q "export GPG_TTY" "$HOME/.zprofile"; then
            touch "$HOME/.zshrc"
            echo -e "\nGPG_TTY=\$(tty)\nexport GPG_TTY" >> "$HOME/.zshrc"
        fi
    fi

    if ! get_gpg_key_info; then
        echo "Generating new GPG Key"
        echo -n "Please enter your Github email: "
        read -r GITHUB_EMAIL
        echo -ne "\nPlease enter your first name: "
        read -r FIRST_NAME
        echo -ne "\nPlease enter your last name: "
        read -r LAST_NAME
        generate_gpg_key
        return 0
    fi

    passphrase=$(op read "op://Private/Operix Github GPG Key Passphrase/password" 2> /dev/null) ||
    { echo -n "GPG Key passphrase not found in 1Password. Please enter it here: " &&
    read -rs passphrase 
    }
    while gpg --dry-run --batch --pinentry-mode loopback --passphrase-fd 3 \
        --passwd "$GPG_KEY_ID" 3<<< "$passphrase" 2>&1 | grep -q 'error'
    do
        echo -ne "\n\nGPG Key passphrase entered was incorrect. Please try again: " &&
        read -rs passphrase 
    done

    echo -e "\nRemoving expired key from Github"
    gh gpg-key delete "$GPG_KEY_ID" --yes ||
    (echo "Failed to delete GPG Key from Github - are you sure you entered the Key ID of" &&
    echo "your Operix GPG Key? Please rerun the script and try again." && exit_invalid)
    
    echo "Renewing your GPG Key's expiration date"
    { echo -e "expire\n120d\nsave\n" | gpg --batch --pinentry-mode loopback \
         --passphrase-fd 3 --command-fd 0 --edit-key "$GPG_KEY_ID" \
        3<<< "$passphrase"
    } >& /dev/null


    echo -e "Rotating your GPG Key's passphrase in 1Password\n"
    op item edit "Operix Github GPG Key Passphrase" \
            --vault "Private" \
            --generate-password 2> /dev/null ||
    op item create \
            --category password \
            --title "Operix Github GPG Key Passphrase" \
            --vault "Private" \
            --generate-password

    echo -e "$passphrase\n$(op read "op://Private/Operix Github GPG Key Passphrase/password")" | 
    gpg --command-fd 0 --pinentry-mode loopback --change-passphrase "$GPG_KEY_ID" >& /dev/null

    gpg --armor -o "$HOME/__gpg_exported__.txt" --export "$GPG_KEY_ID" 2>&1 /dev/null
    

    echo -n "Please enter the name for your GPG Key on Github: "
    local gpg_title
    read -r gpg_title
    { gh gpg-key add "$HOME/__gpg_exported__.txt" -t "$gpg_title" &&
    user_log_message "Successfully renewed Github GPG Key"
    } ||
    { echo "Unable to readd your GPG Key to Github. Please enter:" &&
    echo "gpg --armor --export $GPG_KEY_ID"
    echo "and paste the output into the webpage: https://github.com/settings/gpg/new"
    }
    rm "$HOME/__gpg_exported__.txt" 
    
    echo "When ready, press [Enter/Return], check 'Save in Keychain', then paste to enter"
    echo "your GPG Key Passphrase"
    read -r _
    op read -n "op://Private/Operix Github GPG Key Passphrase/password" | pbcopy
    GPG_TTY=$(tty)
    export GPG_TTY
    local tmp_input
    local tmp_output
    tmp_input=$(mktemp "/tmp/test_input.XXXXXX")
    tmp_output=$(mktemp -u "/tmp/test_output.XXXXXX")
    gpg --local-user "$GPG_KEY_ID" --pinentry-mode ask --output "$tmp_output" --sign "$tmp_input"
    rm "$tmp_input" && rm "$tmp_output"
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

    if ! grep -q "pinentry-program /opt/homebrew/bin/pinentry-mac" "$HOME/.gnupg/gpg-agent.conf" 2> /dev/null; then
        echo "pinentry-program /opt/homebrew/bin/pinentry-mac" >> "$HOME/.gnupg/gpg-agent.conf"
        gpg-connect-agent reloadagent /bye >& /dev/null
    fi

    gpg --armor -o "$HOME/__gpg_exported__.txt" --export "$GPG_KEY_ID" 2>&1 /dev/null

    if [[ "$FLAGS" == *"a"* ]]; then
        gh auth refresh -h github.com -s admin:public_key,admin:gpg_key
    fi

    gh gpg-key add "$HOME/__gpg_exported__.txt" -t "$gpg_title"
    rm "$HOME/__gpg_exported__.txt"

    git config --global commit.gpgsign true
    git config --global tag.gpgsign true
    git config --global user.signingkey "$GPG_KEY_ID"
    
    echo "When ready, press [Enter/Return], check 'Save in Keychain', then paste to enter"
    echo "your GPG Key Passphrase"
    read -r _
    op read -n "op://Private/Operix Github GPG Key Passphrase/password" | pbcopy
    GPG_TTY=$(tty)
    export GPG_TTY
    local tmp_input
    local tmp_output
    tmp_input=$(mktemp -q "/tmp/test_input.XXXXXX" || exit 1)
    tmp_output=$(mktemp -qu "/tmp/test_output.XXXXXX" || exit 1)
    gpg --local-user "$GPG_KEY_ID" --pinentry-mode ask --output "$tmp_output" --sign "$tmp_input" &> /dev/null &&
    rm "$tmp_input" && rm "$tmp_output"
    
}


check_prereqs() {

    echo "Checking prerequisites..."

    if ! brew --version >& /dev/null; then
        eval "$(/opt/homebrew/bin/brew shellenv >& /dev/null)" >& /dev/null || 
        { echo "Error: Homebrew is unavaiable or may not have been installed. Please install" && 
        echo "homebrew and rerun the script" && 
        exit_invalid 
        }
        
        if ! brew --version >& /dev/null; then
            echo "Error: Homebrew is unavaiable or may not have been installed. Please install homebrew"
            echo "and rerun the script"
            exit_invalid
        fi
    fi

    if ! git --version >& /dev/null; then
        echo "Error: Git is unavaiable or may not have been installed. Please install git with"
        echo "'brew install git'"
        echo "and rerun the script"
        exit_invalid
    fi

    if ! op --version >& /dev/null; then
        echo "Error: 1Password CLI may not be installed. Please install 1Password CLI with"
        echo "'brew install --cask 1password-cli'";
        exit_invalid
    fi

    while [[ ! -e "$ONE_PASSWORD_PATH" ]]; 
    do
        echo "Couldn't find 1Password Desktop. If uninstalled, please press [Enter/Return]"
        echo "and install with 'brew install --cask 1password'"
        echo "If installed, please enter the file path to 1Password Desktop"
        echo -n "(path should be something like: $ONE_PASSWORD_PATH): "
        read -r ONE_PASSWORD_PATH
        if [[ $ONE_PASSWORD_PATH == "" ]]; then
            exit_invalid
        fi
    done

    if ! gh --version >& /dev/null; then
        echo "Error: Github CLI may not be installed. Please install Github CLI with"
        echo "'brew install gh'";
        exit_invalid
    fi

    if ! gpg --version >& /dev/null; then
        echo "Error: GPG may not be installed. Please install GPG with"
        echo "'brew install gnupg'";
        exit_invalid
    fi

    if ! pinentry-mac --version >& /dev/null; then
        echo "Error: Pinentry-mac may not be installed. Please install pinentry-mac with"
        echo "'brew install pinentry-mac'"
        exit_invalid
    fi

    echo "Prerequisites met, authorizing Github CLI scopes"
    echo "Please reauthenticate even if already logged in"
    echo -e "Please ${ESC}[1mdo not${ESC}[0m generate a new SSH key to add to your Github account"
    echo "Select 'Skip' instead"
    gh auth login -p ssh -h github.com -s admin:public_key,admin:ssh_signing_key,admin:gpg_key -w

    while ! op account list | grep -q operix >& /dev/null; 
    do
        echo "Operix 1Password account not configued. Please press [Enter/Return] to open"
        echo "directions on how to configure 1Password CLI (follow steps 1 and 2)"
        read -r _
        open "$ONE_PASSWORD_PATH"
        browser_open_link https://developer.1password.com/docs/cli/app-integration/
        echo "Press [Enter/Return] when finished configuring 1Password CLI"
        read -r _
    done
    echo "Signing in to 1Password CLI, please allow access"
    eval "$(op signin)"



}

get_gpg_key_info() {

    if [[ $(gpg --list-secret-keys --with-colons 2> /dev/null | grep -c "sec") == 1 ]]; then
        GPG_KEY_ID=$(cut -d ':' -f5 <<< "$(gpg --list-secret-keys --with-colons 2> /dev/null | grep 'sec')")
    elif [[ $(gpg --list-secret-keys --with-colons 2> /dev/null | grep -c "sec") == 0 ]]; then
        echo "No GPG Keys found on this computer"
        return 1
    else 
        echo "Multiple GPG Keys found on this computer"
        echo "Please enter the GPG Key ID of your Operix GPG Key. The Key ID will look"
        echo "like:     rsa4096/[YOUR-KEY-ID-HERE]"
        echo -n "Press [Enter/Return] to see GPG Keys on this computer:"
        read -r _
        echo -e "\n"
        gpg --list-secret-keys --keyid-format=long 2> /dev/null
        read -r GPG_KEY_ID
        while ! gpg --list-secret-keys "$GPG_KEY_ID" >& /dev/null
        do
            echo "GPG Key with ID: $GPG_KEY_ID not found. Please re-enter the GPG Key ID"
            echo "The Key ID will look like:     rsa4096/[YOUR-KEY-ID-HERE]"
            gpg --list-secret-keys --keyid-format=long 2> /dev/null
            read -r GPG_KEY_ID
        done
    fi
    return 0
}


main() {

    # shellcheck disable=SC1091
    source "$(dirname "$0")/utilities.sh" || 
    (echo "Failed to source utilities.sh, is $0 located in the same directory as utilities.sh?" &&
    exit_invalid)

    handle_command_line "$@"

    if [[ "$FLAGS" == *"c"* ]]; then
        clone_repos
    fi

    if [[ "$FLAGS" == *"r"* ]]; then
        check_prereqs
    fi

    if [[ "$FLAGS" == *"a"* ]]; then 
        initial_manual_installs
    fi

    if [[ "$FLAGS" == *"r"* ]]; then
        delete_ssh_key_github
    fi

    if [[ "$FLAGS" == *"r"* || "$FLAGS" == *"a"* ]]; then
        generate_ssh_key_github
    fi
    
    if [[ "$FLAGS" == *"r"* ]]; then
        renew_gpg_key_github
    fi

    if [[ "$FLAGS" == *"g"* ]]; then
        renew_gpg_key_github
    fi

    if [[ "$FLAGS" == *"a"* ]]; then
        generate_gpg_key
        optional_installs
    fi
    
    print_summary
}

main "$@"
