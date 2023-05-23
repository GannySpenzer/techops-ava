#!/bin/bash

################################################################################
#                               setup.sh                                       #
# Author: Sam Hecht                                                            #
# Date: 5/17/23                                                                #
# Purpose: This is a setup script for quickly boostrapping new devops team     #
#           members with the necessary software, accounts, and keys            #
################################################################################

#TODO: Should these be command line args or entered later in the script?
usage="Usage: ./setup_sh < Github Username > < Github Email > \
< First Name > < Last Name >"

# Ensure there are the correct number of command line arguments
if [[ $4 = "" ]]; then
    echo "$usage"
    exit 1
fi

github_username=$1
github_email=$2
first_name=$3
last_name=$4
TERMINAL_WIDTH=80

# print_stars
# Purpose: Takes in a string and prints it centered between asterisks padding
#           the left and right as follows:
#          ********** Example **********
# Parameters: Takes in 1 string to print
# Returns: Nothing but outputs to stdout
print_stars() {
    
    local length_of_str=${#1}
    
    # Add_pad is set to 1 if the length of the str is odd for formatting
    local add_pad=0
    if [[ $(($length_of_str % 2)) == 1 ]]; then
        add_pad=1
    fi
    local left_pad=$(( ($TERMINAL_WIDTH - $length_of_str) / 2 ))
    for (( i=1; i <= $left_pad; i++ )) do echo -n "*"; done
    echo -n "$1"
    for (( i=1; i <= (($left_pad + $add_pad)); i++ )) do echo -n "*"; done
    echo -ne "\n"
}

# print_msg
# Purpose: To take in a string and print it in a nicely formatted screen
#          with empty lines and asterisks
# Parameters: Takes in a single string
# Returns: Nothing but outputs to stdout
print_msg() {
    echo -e "\n"
    print_stars
    print_stars "$1"
    print_stars
    echo -e "\n"
}

# read_user_decision
# Purpose: This function reads a user decision of 'y' or 'n' and continually 
#          prompts the user until it receives either a 'y' or an 'n'
# Parameters: Takes in a string which represents the software to prompt abt
# Returns: Nothing, but updates the global variable input
read_user_decision() {
    local software=$1
    echo "Would you like to install $software? [y/n]"
    read input
    while [[ "$input" != "n"  &&  "$input" != "y" ]]; do
        echo "Error: expected [y/n] but got $input. Please enter [y/n]"
        echo "Would you like to install $software? [y/n]"
        read input
    done
    
}


print_msg " Welcome to the Setup Script "

# Request user's password to grant sudo access for future commands
echo "You will be asked for your computer password once right away, and never\
 again:"
# TODO: Is it okay that the user MUST enter the password right on the first try?
echo -n "Password:"
read -s password # TODO: Is it unsafe to store password in plaintext like so?
echo ""
echo "$password" | sudo -S echo ""
echo "Root access granted"

print_msg " Configuring zsh profile "
touch $HOME/.zprofile
cat >> $HOME/.zprofile << EOF
echo -n "Terminal session started on "
date
EOF

# Install XCode Command Line Tools and Homebrew
print_msg " Installing XCode Command Line Tools and Homebrew"
NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL \
https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" &&


# Add Homebrew shell configuration
print_msg " Configuring Homebrew Shell "
(echo; echo 'eval "$(/opt/homebrew/bin/brew shellenv)"') >> $HOME/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
export HOMEBREW_NO_ENV_HINTS=TRUE


# Install Terraform
print_msg " Installing Terraform "
brew install terraform --quiet &&

# Install Atmos
print_msg " Installing Atmos "
brew install atmos --quiet &&

# Install Docker Desktop
print_msg " Installing Docker Desktop "
brew install --cask docker --quiet &&

# Install AWS CLI
print_msg " Installing AWS CLI "
sudo softwareupdate --install-rosetta --agree-to-license
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o $HOME/AWSCLIV2.pkg &&
echo "$password" | sudo -S installer -pkg $HOME/AWSCLIV2.pkg -target / &&

# Install Git
print_msg " Installing Git "
brew install git --quiet &&

# Install Github CLI
print_msg " Installing Github CLI "
brew install gh --quiet &&

# Configuring Git
print_msg " Configuring Git "
git config --global user.name "$github_username"
git config --global user.email "$github_email"

# Install OpenVPN
print_msg " Installing OpenVPN "
brew install openvpn &&
brew install --cask openvpn-connect --quiet &&

# Install Slack Desktop
print_msg " Installing Slack Desktop "
brew install --cask slack --quiet &&

# Install Google Chrome
print_msg " Installing Google Chrome "
brew install --cask google-chrome --quiet &&  # TODO: Is the warning an issue?

# Install Github Actions (locally)
print_msg " Installing Github Actions (locally) "
brew install act --quiet &&

# Install Miscrosoft Remote Desktop
print_msg " Installing Microsoft Remote Desktop "
echo "$password" | sudo -S echo "Root access recertified"
brew install --cask microsoft-remote-desktop --quiet &&

# Install 1Password
print_msg " Installing 1Password Desktop "
brew install --cask 1password --quiet &&

# Install 1Password CLI
print_msg " Installing 1Password CLI "
brew install --cask 1password-cli --quiet &&

print_msg " Installing GNU Privacy Guard (for GPG Key Generation) "
brew install gnupg --quiet &&

# Install DisplayLink Manager
print_msg " Installing DisplayLink Manager "
echo "When you press [Enter/Return], a webpage will open. Press \"Download\"."
echo "Then, accept the terms and you will receive a download file. Open it"
echo "and follow the instructions to install DisplayLink Manager"
echo "Note: Password is in clipboard (just paste to paste computer password)"
echo -n "$password" | pbcopy
read var
open /Applications/Google\ Chrome.app
open -a "Google Chrome" \
-u "https://www.synaptics.com/products/displaylink-graphics/downloads/macos"
echo "Make sure to give DisplayLink Manager Screen Recording Access"
echo "When finished, press [Enter/Return] to continue:"
read var

# Log into 1Password Desktop
print_msg " Sign into your 1Password Operix Account "
echo -e "When finished, return to your terminal and press [Enter/Return]:"
open /Applications/1Password.app
# Read so as to wait for next user input before continuing
read var


# Configure 1Password Desktop to work with 1Password CLI
print_msg " Complete steps 1 and 2 from the link which opens "
echo -e "Press [Enter/Return] to open the instructions:"
read var
open /Applications/Google\ Chrome.app
open -a "Google Chrome" \
-u https://developer.1password.com/docs/cli/app-integration/
open /Applications/1Password.app
echo -e "When finished, return to your terminal and press [Enter/Return]:"
read var
echo -e "When prompted, \"Allow Access\" for 1Password to authorize CLI access"
op signin


# Generate SSH Key


# (1) Create Passphrase thru 1Password CLI
print_msg " Setting up Github SSH Key w/ 1Password "
print_msg " 1) Generating Github SSH Key Passphrase in 1Password "
op item create \
    --category password \
    --title "Github SSH Key Passphrase" \
    --vault "Private" \
    --generate-password='letters,digits,symbols,32' &&
    

# (2) Use ssh-keygen to create the SSH Key, use the passphrase from (1)
sshFile="$HOME/.ssh/operix_github_id_ed25519"
print_msg " 2) Generating SSH Key using Passphrase "
ssh-keygen -t ed25519 -C "$github_email" \
-N $(op read "op://Private/Github SSH Key Passphrase/password") \
-f $sshFile &&

# (3) Adding the SSH Key to the SSH-Agent

# Store passphrase in clipboard for easy use
echo $(op read "op://Private/Github SSH Key Passphrase/password") | pbcopy
print_msg " 3) Adding SSH Key to the SSH-Agent "
echo "When prompted for the passphrase, simply paste"
eval "$(ssh-agent -s)"
echo -e "Host github.com \n  AddKeysToAgent yes\n  UseKeychain yes\n\
  IdentityFile $sshFile" >> $HOME/.ssh/config &&
ssh-add --apple-use-keychain $sshFile &&

# (4) Using 1Password Desktop, import the key
print_msg " 4) Follow the directions to import an SSH Key "
echo "When prompted for the passphrase, simply paste"
echo "Import ${sshFile:(7)} into private key"
echo "Feel free to rename the SSH Key in 1Password"
echo "Press [Enter/Return] to see full instructions:"
read var
open /Applications/Google\ Chrome.app
open -a "Google Chrome" -u "https://developer.1password.com/docs/ssh/manage-k\
eys/?utm_source=google&utm_medium=cpc&utm_campaign=18388341772&utm_content=&u\
tm_term=&gclid=Cj0KCQjwmZejBhC_ARIsAGhCqnee_pNsWDWYhk1LVdXB9PCPnEZ_LF0OIY0iue\
_ZgV9DZtSHml0L3kAaAp5JEALw_wcB&gclsrc=aw.ds#import-an-ssh-key"
open /Applications/1Password.app
echo "When finished, press [Enter/Return] to continue:"
read var

# (5) Log into Github using Github CLI 
print_msg " 5) Adding SSH Key to Github "
echo "Select 'Github.com'"
echo "Select $sshFile.pub"
echo "Name your key"
echo "Authenticate by logging in with a web browser"
gh auth login -p ssh &&
gh config set -h github.com git_protocol ssh &&
echo "When finished, return to the terminal and press [Enter/Return]:"
read var

# (6) Configure SSO for SSH Key
print_msg " 6) Configure SSO for new SSH Key "
echo "Press [Enter/Return] and then Configure SSO w/ Operix for the new SSH Key"
read var
open /Applications/Google\ Chrome.app
open -a "Google Chrome" -u https://github.com/settings/keys

print_msg " Finished setting up Github SSH Key "

# Setting up GPG Key
print_msg " Setting up Github GPG Key "

# (1) Generate GPG Key Passphrase in 1Password
print_msg " Generating Github GPG Key Passphrase in 1Password "
op item create \
    --category password \
    --title "Github GPG Key Passphrase" \
    --vault "Private" \
    --generate-password='letters,digits,symbols,32' &&

# (2) Create GPG Key
print_msg " Generating GPG Key "
echo "To increase entropy, move the mouse when you press [Enter/Return]:"
read var

# Generate a temporary file which contains the specifications for the GPG key
cat > __gpg_config__.txt << EOF
    Key-Type: RSA
    Key-Length: 4096
    Name-Real: $first_name $last_name
    Name-Comment: $first_name $last_name's Operix GPG key
    Name-Email: $github_email
    Expire-Date: 120
    Passphrase: $(op read "op://Private/Github GPG Key Passphrase/password")
    %commit
EOF

# Generate the GPG key using the config file created
gpg -q --batch --generate-key __gpg_config__.txt &&
rm __gpg_config__.txt

print_msg " Finished setting up GPG Key "

# (3) Uploading GPG Key to Github
print_msg " Uploading GPG Key to Github "
echo "Enter a title for your Github GPG Key:" 
read gpg_title

#TODO: Only works if this is the 1st GPG Key the user has created. Can this
# be assumed?

# List the secret keys and get the Key-ID of the 1st one (is it ok to hardcode?)
keyListOutput=`echo $(gpg --list-secret-keys --keyid-format=long)` &&
keyListOutputArr=($keyListOutput) &&
signingKey=${keyListOutputArr[3]:(8)} &&

# Export the GPG key to a file for upload to Github
gpg --armor -o __gpg_exported__.txt --export $signingKey &&
gh auth refresh -s write:gpg_key
gh gpg-key add __gpg_exported__.txt -t "$gpg_title" &&
rm __gpg_exported__.txt

git config --global commit.gpgsign true
git config --global user.signingkey $signingKey


# Optional Installations
print_msg " Beginning optional installations "
echo "From now on you will be prompted to determine whether you want to install"
echo "some software or not. The choice is yours."

optionalSoftware=()

# Optionally installs VSCode
print_msg " (Optional) VSCode Installation "
read_user_decision "VSCode"
if [[ "$input" == "y" ]]; then
    brew install --cask visual-studio-code --quiet
    optionalSoftware+=("VSCode")
fi


# Optionally installs zsh
print_msg " (Optional) ZSH Installation "
read_user_decision "ZSH"
if [[ "$input" == "y" ]]; then
    brew install zsh --quiet
    optionalSoftware+=("zsh")

fi


# Optionally installs JetBrains Toolbox
print_msg " (Optional) JetBrains Toolbox Installation "
read_user_decision "JetBrains Toolbox"
if [[ "$input" == "y" ]]; then
    brew install --cask jetbrains-toolbox --quiet
    optionalSoftware+=("JetBrains Toolbox")
fi


# Optionally installs iTerm2
print_msg " (Optional) iTerm2 Installation "
read_user_decision "iTerm2"
if [[ "$input" == "y" ]]; then
    brew install --cask iterm2 --quiet
    optionalSoftware+=("iTerm2")
fi


# Optionally installs Sublime Text
print_msg " (Optional) Sublime Text Installation "
read_user_decision "Sublime Text"
if [[ "$input" == "y" ]]; then
    brew install --cask sublime-text --quiet
    optionalSoftware+=("Sublime Text")
fi


# Optionally installs Firefox
print_msg " (Optional) Firefox Installation "
read_user_decision "Firefox"
if [[ "$input" == "y" ]]; then
    brew install --cask firefox --quiet
    optionalSoftware+=("Firefox")
fi


print_msg " Summary "
echo "Software installed: "
echo "XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop,"
echo "AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, "
echo "DisplayLink Manager, Github Actions, Microsoft Remote Desktop,"
echo -n "1Password Desktop & CLI, "
for software in "${optionalSoftware[@]}"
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

print_msg " Welcome to Operix! "