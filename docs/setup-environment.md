# Getting Started
To setup a new dev environment on MacOS, run the `tools/general/setup.sh` script with the `-a` flag.
It is best to follow along with this video if it's your first time. https://drive.google.com/file/d/1yL2e1fxs4cRakXRAR8VCEdn6UP0fBZWh/view?usp=drive_link

### Usage
Download the `setup.sh` and `utilities.sh` scripts from the `tools/general` folder. Then, make sure they're located in the same folder on your local computer. Navigate to this folder and run
```
chmod +x setup.sh
```
To give the setup.sh script executable permissions. To run the script, enter
```
./setup.sh -a '<Github Username> <Github Email> <First Name> <Last Name>'
```
*Note: The single quotes around the arguments* are *necessary. Additionally, the* `-a` *option must be specified alone (other options are described in further sections of this README)
### Requirements
When running this script with `-a`, _**do not close the terminal window it is run in**_ until the automatic installations all finish.

### Results
After running this script with the `-a` flag, the software installed will be:

XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop, AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, DisplayLink Manager, Github Actions, Microsoft Remote Desktop, 1Password Desktop & CLI, Pinentry-Mac and *optionally* VSCode, ZSH, JetBrains Toolbox, iTerm2, Sublime Text, and Firefox.

Additionally, passphrases for SSH and GPG keys will be placed in 1Password.

# Github Key Rotation
For security reasons, you are _**required**_ to rotate your Github SSH and GPG keys every 120 days. Luckily, this can be done easily on MacOS and Windows with a single script each. Read on for details of how to run these scripts

## First time use
If this is your first time using a script for key rotation but you previously had SSH keys through Github, you must manually delete your SSH key both from Github and locally before running the script.

**Before doing any deletion, clone the [techops](https://github.com/ifscore/techops/) repository to gain access to the script.**

Once the [techops](https://github.com/ifscore/techops/) repo has been cloned, deleting the key from Github can be done easily through [settings](https://github.com/settings/keys). To delete SSH keys locally, navigate to your `~/.ssh` directory and remove or rename the files corresponding to your Github SSH key. (These files will often be something along the lines of `id_ed25519` and `id_ed25519.pub`)

Once your SSH key is deleted/renamed, you can safely run the script to generate new SSH and GPG keys, and enter **DELETED** when the script prompts you to indicate that you have already deleted your SSH key.

## Results
After running this script you will have 
 - Rotated your SSH key
 - Rotated your GPG key (expires in 120 days)
 - Rotated your SSH and GPG key passphrases (new passphrases are stored in 1Password)

## Running the script

### MacOS
**Prerequisites**

You must have installed
- Git - install with `brew install git`
- Github CLI - install with `brew install gh`
- 1Password CLI - install with `brew install --cask 1password-cli`
- 1Password Desktop - install with `brew install --cask 1password`
- GNUPG - install with `brew install gnupg`
- Pinentry-Mac - install with `brew install pinentry-mac`

If any of these software are not installed, the script will prompt you to install them

**Usage**

The `scripts/setup.sh` script's `-r` flag can be used to rotate Github SSH and GPG Keys.
```
./scripts/setup.sh -r <Github Email>
```
### Windows
**Prerequisites**

You must have
- [Git](https://git-scm.com/download/win) (and have `C:\Program Files\Git\bin\git.exe` in your `$PATH` environment variable)
- [Github CLI](https://cli.github.com/manual/installation)
- [1Password CLI](https://developer.1password.com/docs/cli/get-started/#install) & [1Password Desktop](https://1password.com/downloads/windows/)
- Powershell script executable permissions 
  - To update your Powershell permissions, type `Set-ExecutionPolicy [YOUR-POLICY-HERE]` in Powershell
    - You may use `Set-ExecutionPolicy -Scope Process Bypass` to grant adequate permissions for just this Powershell session
    - Check out this [link](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-7.3) to learn more about which Powershell Execution Policy may be right for you

If any of this software is not installed, the script will prompt you to install it.

**Usage**

The `scripts\rotate_keys.ps1` powershell script can be used to rotate Github SSH and GPG keys. Run the script by **opening Powershell as administrator** and entering
```
.\scripts\rotate_keys.ps1 <Github Email>
```

## GPG key rotation
**Usage**

The `scripts/setup.sh` script's `-g` flag can be used to rotate Github GPG Keys.
```
./scripts/setup.sh -g <Github Email>
```

# Cloning all Repos
Running the `setup.sh` script with the `-c` flag will clone all ifscore organization repositories (which you have access to) to your local device in the location `$HOME/code/operix/<repo>`.