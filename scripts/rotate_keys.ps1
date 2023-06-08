# rotate_keys.ps1

Param(
    [string] $s, [string] $g
)

[string]$global:GITHUB_EMAIL = ""
[string]$global:FIRST_NAME = ""
[string]$global:LAST_NAME = ""
[switch]$global:S_FLAG = $false
[switch]$global:G_FLAG = $false

[char]$global:ESC = [char]27
[int]$global:TERMINAL_WIDTH = 80
[int]$global:SUCCESS = 0
[int]$global:FAILURE = 1

[string]$global:SSH_KEY_NAME = ""
[string]$global:SSH_FILE = "$HOME\.ssh\operix_github_id_ed25519"
[string]$global:ONE_PASSWORD_BIN_PATH = "$HOME\AppData\Local\1Password\app\8\1Password.exe"

[string]$global:GPG_KEY_ID = ""
[string]$global:GPG_KEY_FINGERPRINT = ""
[switch]$global:DELETED_GPG_KEY = $false

[string]$global:SUMMARY= ""

function Write-UserMessage([string]$message = "") {
    Write-Host
    Write-Stars
    Write-Stars "$message"
    Write-Stars
    Write-Host
}

function Write-Stars([string]$message = "") {
    
    if ($message.length -eq 0) {
        for ($i = 0; $i -lt $TERMINAL_WIDTH; $i++) {
            Write-Host -NoNewline "*"
        }
        Write-Host
        return
    }
    # Add_pad is set to 1 if the length of the str is odd for formatting
    $add_pad = 0
    if (($message.length % 2) -eq 1) {
        $add_pad = 1
    }
    # Calculate how many asterisks go to the left using floor and arithmetic
    $left_pad = [Math]::Floor([decimal]((($TERMINAL_WIDTH - $message.length) / 2) - 1))
    for ($i = 0; $i -lt $left_pad; $i++) {
        Write-Host -NoNewline "*"
    }
    Write-Host -NoNewline " $message "
    for ($i = 0; $i -lt ($left_pad + $add_pad); $i++) {
        Write-Host -NoNewline "*"
    }
    Write-Host
}

function Read-UserDecision([string]$prompt) {
   
    $user_input = Read-Host "$prompt"

    while ($user_input -ne "n" -and $user_input -ne "y") {
        Write-Host "Error: expected [y/n] but got $user_input. Please enter [y/n]"
        $user_input = Read-Host $prompt
    }
    return $user_input
}

function Read-CommandLineArgs {
    $usage = ".\rotate_keys.ps1 [options] 
    options: 
        [ -s '< Github Email >' ] 
            # Rotates an SSH Key (deletes old and creates new) 
        [ -g '< Github Email > < First Name > < Last Name >' ] 
            # Rotates a GPG Key (deletes old and creates new)"    

    if ($s -eq "" -and $g -eq "") {
        Write-Error "This script must be specified with a valid flag.`n$usage"
        Exit
    } 
    if ($s -ne "") {
        [array]$s_args = $s.Split()
        if($s_args.length -ne 1) {
            Write-Error "-s flag must have 1 argument after it.`n$usage"
            exit(1)
        }
        $global:GITHUB_EMAIL = $s_args[0]
        $global:S_FLAG = $true
    } 
    if ($g -ne "") {
        Write-Error "Please don't use the -g flag for now. GPG Key rotation may not be necessary"
        exit(1)
        [array]$g_args = $g.Split()
        if($g_args.length -ne 3) {
            Write-Error "-g flag must have 3 arguments after it.`n$usage"
            exit(1)
        }
        $global:GITHUB_EMAIL = $g_args[0]
        $global:FIRST_NAME = $g_args[1]
        $global:LAST_NAME = $g_args[2]
        $global:G_FLAG = $true
    }
}

function Read-SSHKeyName {
    $global:SSH_KEY_NAME = Read-Host "Unable to locate SSH Key. Please enter the name of your SSH Key in 1Password"
    $public_key = "$(op read "op://Private/$SSH_KEY_NAME/public key")" 2> $null
    if ($LASTEXITCODE -eq $global:SUCCESS) {
        Write-Host "Success"
        return "$public_key"
    } else {
        return Read-SSHKeyName
    }
}

function Get-SignedInStatus {
    op account get $null 2>&1
    return $LASTEXITCODE
}

function Invoke-SignIn {
    Invoke-Expression $(op signin) 2> $null
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        Write-Host "Incorrect password. Please try again"
        Invoke-SignIn
    }
}

function Remove-SSHKeyGithub {

    Write-UserMessage "Deleting old SSH Key"
    Write-Host "If you already deleted your SSH Key from Github, don't have an SSH Key in"
    Write-Host "1Password, or never had one in the first place, enter the character: $esc[1ma$esc[0m"
    Write-Host "Otherwise, enter any other letter (or simply press [Enter/Return]) to"
    $user_input = Read-Host "automatically delete your SSH Key from Github"
    if ("$user_input" -eq "a") {
        Write-Host "`nSSH Key must be deleted manually. If you already manually deleted the key, you"
        Write-Host "may continue as normal. Otherwise, please refer to Readme.md for more info"
        Write-Host "on how to delete your SSH Key"
        return $global:FAILURE
    }
    Write-Host "SSH Key is about to be deleted"

    Write-Host "Authorizing Github CLI scopes"
    gh auth refresh -h github.com -s admin:public_key,admin:ssh_signing_key

    Write-Host "Signing in to 1Password CLI, please allow access, login, or configure if necessary"
    $is_signed_in = Get-SignedInStatus
    if ($is_signed_in -ne $global:SUCCESS) {
        Invoke-SignIn
    }


    Write-Host "Attempting to find the SSH Key in 1Password"

    $global:SSH_KEY_NAME = "Operix Github SSH Key"
    [string]$public_key = "$(op read "op://Private/$global:SSH_KEY_NAME/public key")" 2> $null
    if ($LASTEXITCODE -eq $global:SUCCESS) {
        Write-Host "Success"
    } else {
        $global:SSH_KEY_NAME  = "operix_github_id_ed25519"
        $public_key = "$(op read "op://Private/$global:SSH_KEY_NAME/public key")" 2> $null
        if ($LASTEXITCODE -eq $global:SUCCESS) {
            Write-Host "Success"
        } else {
            $public_key = Read-SSHKeyName
        }
    }

    [array]$public_key_arr = $public_key.Split()
    $public_key = $public_key_arr[1]
    
    [string]$sshKeyOutput = $(gh ssh-key list)
    [array]$sshKeyOutputArr = $sshKeyOutput.Split()
    [string]$sshKeyID = ""
    [int]$index = 0

    foreach ($word in $sshKeyOutputArr) {
        # If we find the public key, the id is 2 words to the right
        if ("$word" -eq "$PUBLIC_KEY") {
            $sshKeyID = $sshKeyOutputArr[$index + 2]
        }
        $index = $index + 1
    }
    if (Test-Path "$global:SSH_FILE") {
        Remove-Item "$global:SSH_FILE"
    }
    if (Test-Path "$global:SSH_FILE.pub") {
        Remove-Item "$global:SSH_FILE.pub"
    }
    gh ssh-key delete "$sshKeyID" -y
    if ($LASTEXITCODE -eq $global:SUCCESS) {
        Write-Host "SSH Key was successfully deleted"
        return $global:SUCCESS
    } else {
        Write-Host "There was an issue deleting your Github SSH Key, please manually delete it on Github.com"
        return $global:FAILURE
    }
    return $global:SUCCESS
}

function Get-GPGKeyFingerprint([int]$line_index, [array]$keyListOutputArr) {
    [int]$FINGERPRINT_INDEX = 9
    $line_index = $line_index - 1

    while ($line_index -gt -1) {
        if ($keyListOutputArr[$line_index][0] -eq "fpr") {
            return $keyListOutputArr[$line_index][$FINGERPRINT_INDEX]
        }
        $line_index = $line_index - 1
    }
    Write-Error "Unable to find GPG Fingerprint. Exiting now."
    exit(1)
}

function Get-GPGKeyID([int]$line_index, [array]$keyListOutputArr) {
    [int]$KEY_ID_INDEX = 4
    $line_index = $line_index - 1

    while ($line_index -gt -1) {
        if ($keyListOutputArr[$line_index][0] -eq "sec") {
            return $keyListOutputArr[$line_index][$KEY_ID_INDEX]
        }
        $line_index = $line_index - 1
    }
    Write-Error "Unable to find GPG ID. Exiting now."
    exit(1)
}
function Get-GPGKeyInfo() {
    $keyListOutput = $(gpg --list-secret-keys --with-colons 2> $null)
    [array]$keyListOutputArr = $keyListOutput.Split("`n")
    [int]$index = 0
    [int]$COMMENT_INDEX = 9
    foreach ($line in $keyListOutputArr) {
        $keyListOutputArr[$index] = $line.Split(":")
        $lineArr = $line.Split(":")
        if ($lineArr[0] -eq "uid") {
            if ($lineArr[$COMMENT_INDEX].Contains("Operix")) {
                # We found Operix, so the fingerprint and ID can be found above
                $global:GPG_KEY_FINGERPRINT = Get-GPGKeyFingerprint $index $keyListOutputArr
                $global:GPG_KEY_ID = Get-GPGKeyID $index $keyListOutputArr
            }
        }
        $index = $index + 1
    }
}

function Remove-GPGKeyGithub() {

    Write-UserMessage "Deleting old GPG Key"
    Write-Host "If you already deleted your GPG Key from Github, or never had one"
    Write-Host "in the first place enter the character: $esc[1ma$esc[0m"
    Write-Host "Otherwise, enter any other letter (or simply press [Enter/Return]) to delete"
    $user_input = Read-Host "your GPG Key from Github"
    if ($user_input -eq "a") {
        Write-Host "`nGPG Key must be deleted manually. If you already manually deleted the key, you"
        Write-Host "may continue as normal. Otherwise, please refer to Readme.md for more info"
        Write-Host "on how to delete your GPG Key"
        return $global:FAILURE
    }
    Write-Host "GPG Key is about to be deleted"
    $global:DELETED_GPG_KEY = $true
    Get-GPGKeyInfo
    gpg --batch --yes --delete-secret-key "$GPG_KEY_FINGERPRINT"
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        Write-Host "Failed to delete GPG Key locally - was it not created with this script in"
        Write-Host "the 1st place? Please manually delete your GPG Key from your computer and"
        Write-Host "refer to the README.md file for more instructions"
        exit(1)
    }
    
    Write-Host "Authorizing Github CLI scopes"

    gh auth refresh -h github.com -s admin:public_key,admin:gpg_key
    gh gpg-key delete "$GPG_KEY_ID" -y
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        Write-Host "Failed to delete GPG Key from Github - was it not created with this script in"
        Write-Host "the 1st place? Please manually delete your GPG Key from Github and"
        Write-Host "refer to the README.md file for more instructions"
        exit(1)
    }
    return $global:SUCCESS
}


function New-GPGKeyGithub() {

    Write-UserMessage "Setting up Github GPG Key w/ 1Password"
    Read-Host "When ready to continue, press [Enter/Return]"
    
    $is_signed_in = Get-SignedInStatus
    if ($is_signed_in -ne $global:SUCCESS) {
        Invoke-SignIn
    }
    
    op item edit "Operix Github GPG Key Passphrase" `
            --vault "Private" `
            --generate-password 2> $null
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        op item create `
                --category password `
                --title "Operix Github GPG Key Passphrase" `
                --vault "Private" `
                --generate-password
    }

    Write-Host "Created new Passphrase for Github GPG Key and stored it in 1Password"

    Write-UserMessage "Generating GPG Key"
    Read-Host "To increase entropy, move the mouse when you press [Enter/Return]"
    Write-Host "(this may take a moment to complete)"

    $gpg_config_contents = "Key-Type: RSA
Key-Length: 4096
Name-Real: $global:FIRST_NAME $global:LAST_NAME
Name-Comment: $global:FIRST_NAME $global:LAST_NAME's Operix GPG key
Name-Email: $global:GITHUB_EMAIL
Expire-Date: 120
Passphrase: $(op read "op://Private/Operix Github GPG Key Passphrase/password")
%commit
"
    New-Item -Path "$HOME" -Name "__gpg_config__.txt" -ItemType "file" -Value "$gpg_config_contents" -Force > $null
    gpg -q --batch --generate-key "$HOME/__gpg_config__.txt"
    Remove-Item "$HOME/__gpg_config__.txt"

    Write-UserMessage "Uploading GPG Key to Github"
    $gpg_title = Read-Host "Enter a title for your Github GPG Key" 

    Get-GPGKeyInfo

    gpg --armor -o "$HOME/__gpg_exported__.txt" --export "$GPG_KEY_ID" 2> $null

    if (-not $global:DELETED_GPG_KEY) {
        gh auth refresh -h github.com -s admin:public_key,admin:gpg_key
    }
    gh gpg-key add "$HOME/__gpg_exported__.txt" -t "$gpg_title"
    Remove-Item "$HOME/__gpg_exported__.txt"

    git config --global commit.gpgsign true
    git config --global user.signingkey "$GPG_KEY_ID"

    Write-UserMessage "Finished setting up Github GPG Key"
    return $global:SUCCESS
}

function New-SSHKeyGithub {

    Write-UserMessage "Setting up Github SSH Key w/ 1Password"
    Read-Host "When ready to continue, press [Enter/Return]"
    
    $is_signed_in = Get-SignedInStatus
    if ($is_signed_in -ne $global:SUCCESS) {
        Invoke-SignIn
    }
    
    op item edit "Operix Github SSH Key Passphrase" `
            --vault "Private" `
            --generate-password 2> $null
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        op item create `
                --category password `
                --title "Operix Github SSH Key Passphrase" `
                --vault "Private" `
                --generate-password
    }
    
    Write-Host "`nCreated new Passphrase for Github SSH Key and stored it in 1Password"
    Read-Host "When ready to continue, press [Enter/Return]"
    
    New-Item -Path "$HOME" -Name ".ssh" -ItemType "directory" -Force > $null
    ssh-keygen -t ed25519 -C "$global:GITHUB_EMAIL" `
    -N "$(op read "op://Private/Operix Github SSH Key Passphrase/password")" `
    -f "$global:SSH_FILE"
    
    op read "op://Private/Operix Github SSH Key Passphrase/password" | Set-Clipboard
    Write-Host "When prompted for the passphrase, simply paste"
    Get-Service -Name ssh-agent | Set-Service -Startuptype Manual
    Invoke-Expression "ssh-agent -s"
    ssh-add "$global:SSH_FILE"
    
    $user_input = Read-UserDecision "Do you currently have an SSH Key item in 1Password? [y/n]"

    if ($user_input -eq "n") {
        Write-Host "`n`nFollow the directions in the link which opens to import an SSH Key to 1Password"
        $substr_sshFile = $global:SSH_FILE.Substring($global:SSH_FILE.length - 24, 24)
        Write-Host "1) Import $substr_sshFile into private key $esc[1m(without .pub)$esc[0m"
        Write-Host "2) When prompted for the passphrase, simply paste"
        Write-Host "3) $esc[1mPlease name the key 'Operix Github SSH Key' in 1Password$esc[0m"
        Read-Host "Press [Enter/Return] to open link to see full instructions"
        Start-Process "https://developer.1password.com/docs/ssh/manage-k`
eys/?utm_source=google&utm_medium=cpc&utm_campaign=18388341772&utm_content=&u`
tm_term=&gclid=Cj0KCQjwmZejBhC_ARIsAGhCqnee_pNsWDWYhk1LVdXB9PCPnEZ_LF0OIY0iue`
_ZgV9DZtSHml0L3kAaAp5JEALw_wcB&gclsrc=aw.ds#import-an-ssh-key"
        Start-Process -FilePath "$global:ONE_PASSWORD_BIN_PATH" -RedirectStandardOutput "NUL"
        Read-Host "When finished, press [Enter/Return] to continue"
    } else {
        Write-Host "`n`nFollow the directions on 1Password Desktop to update your SSH Key in 1Password"
        Write-Host "`nWhen prompted for the passphrase, simply paste"
        Write-Host "1) Open your $esc[1m$global:SSH_KEY_NAME$esc[0m item in 1Password"
        Write-Host "2) Click edit, then 'Replace Private Key', then 'Import a Key File' and select"
        $substr_sshFile = $global:SSH_FILE.Substring($global:SSH_FILE.length - 24, 24)
        Write-Host "$substr_sshFile $esc[1m(without .pub)$esc[0m"
        Read-Host "Press [Enter/Return] to open 1Password Desktop"
        Start-Process -FilePath "$global:ONE_PASSWORD_BIN_PATH" -RedirectStandardOutput "NUL"
        Read-Host "When finished, press [Enter/Return] to continue"
    }

    $githubSSHKeyName = Read-Host "Enter a name for your SSH Key on Github"
    gh auth refresh -h github.com -s admin:public_key,admin:ssh_signing_key
    gh ssh-key add "$global:SSH_FILE.pub" -t "$githubSSHKeyName" --type authentication

    Write-Host "Now, configure SSO for new SSH Key on Github.com"
    Read-Host "Press [Enter/Return] to open a link to Configure SSO w/ Operix on Github.com"
    Start-Process "https://github.com/settings/keys"
    Read-Host "Press [Enter/Return] when finished"
    Write-UserMessage "Finished setting up Github SSH Key"
    return $global:SUCCESS
}

function Confirm-Prereqs() {

    Invoke-Expression 'gh --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        Write-Error "Must have Github CLI installed to run this script.
               Please run 'choco install gh' or follow directions on https://cli.github.com/manual/installation"
        exit(1)
    }

    Invoke-Expression 'op --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        Write-Error "Must have 1Password CLI installed to run this script.
               Please follow dirctions on https://developer.1password.com/docs/cli/get-started/#install"
        exit(1)
    }

    while (-Not (Test-Path $global:ONE_PASSWORD_BIN_PATH)) {
        Write-Host "Do you have 1Password Desktop installed? If so, please enter
        the full path to 1Password.exe (script couldn't locate it)"
        $user_input = Read-Host "If not, please enter 'no' and install it at https://1password.com/downloads/windows/"
        if ("$user_input" -eq "no") {
            Write-Error "Must have 1Password Desktop installed to run this script
                   after install, follow directions at https://developer.1password.com/docs/cli/get-started#sign-in"
            exit(1)
        } else {
            Write-Host "Successfully found 1Password.exe"
            $global:ONE_PASSWORD_BIN_PATH = "$user_input"
        }
    }

    Invoke-Expression 'gpg --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        Write-Error "Must have gnupg installed to run this script.`n`
        Please run 'choco install gnupg' or follow directions on https://gnupg.org/download/"
        exit(1)
    }

    Invoke-Expression 'git --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        Write-Error "Error: Must have git installed and available on `$PATH."
        "If git is not installed, install it here: https://git-scm.com/download/win"
        "If git is installed but not in your path, put 'C:\Program Files\Git\bin\git.exe'"
        "in your `$PATH environment variable in advanced system settings or follow"
        "directions here https://linuxhint.com/add-git-to-path-windows/"
        exit(1)
    }

    Write-Host "All prerequisites are installed"
}

function main() {

    Confirm-Prereqs
    Read-CommandLineArgs $args

    Write-UserMessage "Welcome to the key-rotating script"
    Write-Host "Please login to Github CLI"
    
    gh auth login -p ssh
    gh config set -h github.com git_protocol ssh

    
    if ($global:S_FLAG) {
        $remove_SSHKeyGithub_result = Remove-SSHKeyGithub
        if ($remove_SSHKeyGithub_result -eq $global:SUCCESS) {
            $global:SUMMARY = $global:SUMMARY + "Successfully deleted SSH Key`n"
        }
        $user_input = Read-UserDecision "Would you like to generate a new SSH Key? [y/n]"
        if ($user_input -eq "y") {
            if (New-SSHKeyGithub  -eq $global:SUCCESS) {
                $global:SUMMARY = $global:SUMMARY + "Successfully created a new SSH Key`n"
            }
        }
        
    }
    if ($global:G_FLAG) {
        $remove_GPGKeyGithub_result = Remove-GPGKeyGithub
        if ($remove_GPGKeyGithub_result -eq $global:SUCCESS) {
            $global:SUMMARY = $global:SUMMARY + "Successfully deleted GPG Key`n"
        }
        $user_input = Read-UserDecision "Would you like to generate a new GPG Key? [y/n]"
        if ($user_input -eq "y") {
            if (New-GPGKeyGithub  -eq $global:SUCCESS) {
                $global:SUMMARY = $global:SUMMARY + "Successfully created a new GPG Key`n"
            }        
        }
    }

    Write-UserMessage "Summary"
    Write-Host "$global:SUMMARY"
    Write-Host "Note: Any keys created must be rotated in 120 days, so on"
    (Get-Date).AddDays(120)
}


main $args
