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
The `scripts/setup.sh` script's `-s` and `-g` flags can be used to rotate Github SSH and GPG Keys respectively.

### Prerequisites
You must have installed
- Git
- Github CLI
- 1Password CLI & 1Password Desktop
- GNUPG (for `-g` flag only)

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
      [ -s '< Github Email >' ] 
          # Rotates an SSH Key (deletes old and creates new) 
      [ -g ] 
          # Rotates a GPG Key (renews key and rotates passphrase)
```
*Note: The* `-s` *and* `-g` *flags can be specified together.*

### First time use
If this is your first time using the script for SSH key rotation but you previously had SSH keys through Github, you must manually delete your SSH key both from Github and locally before running the script. Deleting the key from Github can be done easily through [settings](https://github.com/settings/keys). To delete SSH keys locally, simply navigate to your `~/.ssh` directory and remove or rename the files corresponding to your Github SSH key.

Once your SSH key is deleted, you can safely run the `-s` option to generate new SSH keys, and enter **DELETED** when the script prompts you to indicate that you have already deleted your key.

For GPG Key rotation, the script should be able to handle renewal and creation of GPG keys without any prior inputs.

**Please use this script to rotate your keys every 120 days**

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
