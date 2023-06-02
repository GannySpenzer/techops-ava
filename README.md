# techops
Welcome to Techops!

## setup.sh
This script can set up a new dev environment and help with Github SSH and GPG
key rotating.

### Usage
Clone the techops directory and navigate to the scripts folder. Then, type
```
chmod +x setup.sh
```
To give the setup.sh script executable permissions. To run the script, enter
```
./setup.sh [options] 
  options: 
      [ -a '< Github Username > < Github Email > < First Name > < Last Name >' ] 
          # Performs all setup (including SSH and GPG Key Generation) 
      [ -s '< Github Email >' ] 
          # Rotates an SSH Key (deletes old and creates new) 
      [ -g '< Github Email > < First Name > < Last Name >' ] 
          # Rotates a GPG Key (deletes old and creates new)
```
*Note: The single quotes around the arguments for each flag are neccessary. Additionally, the* `-a` *option encompasses the* `-s` *and* `-g` *options, so the* `-a` *option must be specified alone (the* `-s` *and* `-g` *options may be specified together, each with their correct arguments).*

**When running this script with `-a`, please make sure not to close the terminal window it is run in until the automatic installations all finish.**

### First time use
If this is your first time using the script for SSH and GPG key rotation but you previously had SSH and GPG keys through Github, you must manually delete your SSH and GPG Keys both from Github and locally before running the script. Deleting the keys from Github can be done easily through [settings](https://github.com/settings/keys). To delete SSH keys locally, simply navigate to your `~/.ssh` directory and remove the files corresponding to your Github SSH key. To delete GPG Keys locally, you'll want to use the
```
gpg --list-secret-keys --keyid-format=long
```
command to list all of your keys (if you get a message about corrupted trustdb, run the commands suggested by gpg). Then, copy the 64-character key ID (the line below the `sec` line) and then type the command
```
gpg --batch --yes --delete-secret-key [YOUR-KEY-ID-HERE]
```
replacing `[YOUR-KEY-ID-HERE]` with your key ID. If you have trouble with this, this [website](https://linuxhint.com/delete-gpg-keys-linux/) can help.

Once all keys are deleted, you can safely run the `-s` and `-g` options to generate new keys, and enter **a** when the script prompts you to to indicate that you have already deleted your keys.

### Summary
After running this script with the `-a` flag, the software installed will be:

XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop, AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, DisplayLink Manager, Github Actions, Microsoft Remote Desktop, 1Password Desktop & CLI, and *optionally* VSCode, ZSH, JetBrains Toolbox, iTerm2, Sublime Text, and Firefox.

Additionally, passphrases for SSH and GPG keys will be placed in 1Password.

**Please use this script to rotate your keys every 120 days**
