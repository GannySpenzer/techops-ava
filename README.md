# techops
Welcome to Techops!

# Getting Started
To setup a new dev environment on MacOS, run the `scripts/setup.sh` script with the `-a` flag.

### Usage
Download the `setup.sh` and `utilities.sh` scripts from the `scripts` folder. Then, make sure they're located in the same folder on your local computer. Navigate to this folder and run
```
chmod +x setup.sh
```
To give the setup.sh script executable permissions. To run the script, enter
```
./setup.sh [options] 
  options: 
      [ -a '< Github Username > < Github Email > < First Name > < Last Name >' ] 
          # Performs all setup (including SSH and GPG Key Generation)
```
*Note: The single quotes around the arguments* are *necessary. Additionally, the* `-a` *option must be specified alone (other options are described in further sections on [Github Key Rotation]([https://github.com/settings/keys](https://github.com/ifscore/techops/edit/DEVOPS-78-windows-key-rotation/README.md#github-key-rotation))*

### Requirements
When running this script with `-a`, _**do not close the terminal window it is run in**_ until the automatic installations all finish.

### Summary
After running this script with the `-a` flag, the software installed will be:

XCode-Command Line Tools, Homebrew, Terraform, Atmos, Docker Desktop, AWS CLI, Git, Github CLI, OpenVPN, Slack Desktop, Google Chrome, DisplayLink Manager, Github Actions, Microsoft Remote Desktop, 1Password Desktop & CLI, and *optionally* VSCode, ZSH, JetBrains Toolbox, iTerm2, Sublime Text, and Firefox.

Additionally, passphrases for SSH and GPG keys will be placed in 1Password.

# Github Key Rotation
For security reasons, you are _**required**_ to rotate your Github SSH and GPG keys every 120 days. Luckily, this can be done easily on MacOS and Windows with a single script each. Read on for details of how to run these scripts

## MacOS
The `scripts/setup.sh` script's `-r` flag can be used to rotate Github SSH and GPG Keys.

### Prerequisites
You must have installed
- Git - install with `brew install git`
- Github CLI - install with `brew install gh`
- 1Password CLI - install with `brew install --cask 1password-cli`
- 1Password Desktop - install with `brew install --cask 1password`
- GNUPG - install with `brew install gnupg`

If any of these software are not installed, the script will prompt you to install them

### Usage
Clone the techops directory and navigate to the scripts folder. Then, type
```
chmod +x setup.sh
```
To give the setup.sh script executable permissions. To run the script, enter
```
./setup.sh [options] 
  options:
      [ -r < Github Email > ] 
          # Rotates SSH and GPG Keys 
```

### First time use
If this is your first time using the script for key rotation but you previously had SSH keys through Github, you must manually delete your SSH key both from Github and locally before running the script.

**Before doing any deletion, clone the [techops](https://github.com/ifscore/techops/) repository to gain access to the script.**

Once the [techops](https://github.com/ifscore/techops/) repo has been cloned, deleting the key from Github can be done easily through [settings](https://github.com/settings/keys). To delete SSH keys locally, navigate to your `~/.ssh` directory and remove or rename the files corresponding to your Github SSH key. (These files will often be something along the lines of `id_ed25519` and `id_ed25519.pub`)

Once your SSH key is deleted/renamed, you can safely run the `-r` option to generate new SSH and GPG keys, and enter **DELETED** when the script prompts you to indicate that you have already deleted your SSH key.

### Results
After running this script you will have

- SSH
  - Deleted your old SSH Key
  - Created a new SSH Key
  - Uploaded the new SSH Key to Github
  - Have your new SSH Key and new SSH Key Passphrase in 1Password
- GPG
  - Renewed your old GPG Key
  - Reuploaded it to Github
  - Have your new GPG Key Passphrase in 1Password

**Please use this script to rotate your keys every 120 days. When your commits become unverified this means that your GPG key has expired and both keys must be rotated through the script.**

## Windows
The `scripts/rotate_keys.ps1` script's `-s` and `-g` flags can be used to rotate Github SSH and GPG keys respectively.
**The** `-g` **flag is currently unsupported, only the** `-s` **flag is currently supported**

### Prerequisites
You must have installed
- Git (and have `C:\Program Files\Git\bin\git.exe` in your `$PATH` environment variable)
- Github CLI
- 1Password CLI & 1Password Desktop
- GNUPG
- Powershell script executable permissions 
  - To update your Powershell permissions, type `Set-ExecutionPolicy [YOUR-POLICY-HERE]` in Powershell
    - You may use `Set-ExecutionPolicy -Scope Process Bypass` to grant adequate permissions for just this Powershell session
    - Check out this [link](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-7.3) to learn more about which Powershell Execution Policy may be right for you

### Usage
Run the script by opening Powershell as administrator and typing
```
.\rotate_keys.ps1 [options] 
    options: 
        [ -s '< Github Email >' ] 
            # Rotates an SSH Key (deletes old and creates new) 
        [ -g '< Github Email > < First Name > < Last Name >' ] 
            # Rotates a GPG Key (deletes old and creates new)
 ```
 
 **Please use the script to rotate your keys every 120 days**

# Cloning all Repos
Running the `setup.sh` script with the `-c` flag will clone all ifscore organization repositories (which you have access to) to your local device in the location `$HOME/code/operix/<repo>`.
