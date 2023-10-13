#Requires -RunAsAdministrator
# rotate_keys.ps1

[string]$global:GITHUB_EMAIL = ""
[string]$global:FIRST_NAME = ""
[string]$global:LAST_NAME = ""
[switch]$global:S_FLAG = $false
[switch]$global:G_FLAG = $false

[char]$global:ESC = [char]27
[char]$global:CARRIAGE_RETURN = [char]13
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
[string]$global:USAGE= "Usage: .\rotate_keys.ps1 <Github Email> 
    # Rotates SSH and GPG Keys"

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
    Write-Host $args.Length
    Write-Host "args[0] is:" $args[0]
    if ($null -eq $args[0] -or '' -eq $args[0]) {
        Write-Error "This script must be specified with your Github Email.`n$global:USAGE"
        Exit
    } 
    $global:GITHUB_EMAIL = $args[0]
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
    Invoke-Expression -Command "$(op signin --account operix.1password.com) 3> `$null"
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        Write-Host "Incorrect password. Please try again"
        Invoke-SignIn
    }
}

function Remove-SSHKeyGithub {

    Write-UserMessage "Deleting old SSH Key"
    Write-Host "If you already deleted your SSH Key from Github, don't have an SSH Key in"
    Write-Host "1Password, or never had one in the first place, enter the word: $ESC[1mDELETED$ESC[0m"
    Write-Host "Otherwise, enter any other letter (or simply press [Enter/Return]) to"
    $user_input = Read-Host "automatically delete your SSH Key from Github"
    if ("$user_input" -eq "DELETED") {
        Write-Host "`nSSH Key must be deleted manually. If you already manually deleted the key, you"
        Write-Host "may continue as normal. Otherwise, please refer to Readme.md for more info"
        Write-Host "on how to delete your SSH Key"
        return $global:FAILURE
    }
    Write-Host "SSH Key is about to be deleted"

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
        $parent_dir = $(Split-Path -Path "$global:SSH_FILE" -Parent)
        $new_name = "OLD-" + $(Split-Path -Path "$global:SSH_FILE" -Leaf) + "-$(Get-Date -Format 'MM-dd-yy')"
        if (Test-Path "$parent_dir\$new_name") {
            Remove-Item -Path "$parent_dir\$new_name"
        }
        Rename-Item -Path "$global:SSH_FILE" -NewName "$parent_dir\$new_name"
    }
    if (Test-Path "$global:SSH_FILE.pub") {
        $parent_dir = $(Split-Path -Path "$global:SSH_FILE.pub" -Parent)
        $new_name = "OLD-" + $(Split-Path -Path "$global:SSH_FILE" -Leaf) + "-$(Get-Date -Format 'MM-dd-yy').pub"
        if (Test-Path "$parent_dir\$new_name") {
            Remove-Item -Path "$parent_dir\$new_name"
        }
        Rename-Item -Path "$global:SSH_FILE.pub" -NewName "$parent_dir\$new_name"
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
    if ($(gpg --list-secret-keys --with-colons 2> $null | Select-String -pattern "sec").Length -eq 1) {
        $global:GPG_KEY_ID = $(gpg --list-secret-keys --with-colons 2> $null | Select-String -pattern 'sec') |
        ForEach-Object {
            $_.ToString().Split(":")[4]
        }
    } elseif($(gpg --list-secret-keys --with-colons 2> $null | Select-String -pattern "sec").Length -eq 0) {
        Write-Host "No GPG Keys found on this computer"
        return $global:FAILURE
    } else {
        Write-Host "Multiple GPG Keys found on this computer"
        Write-Host "Please enter the GPG Key ID of your Operix GPG Key. The Key ID will look"
        Write-Host "like:     rsa4096/[YOUR-KEY-ID-HERE]"
        $null = Read-Host "Press [Enter/Return] to see GPG Keys on this computer"
        Write-Host "`n"
        gpg --list-secret-keys --keyid-format=long 2> $null
        $global:GPG_KEY_ID = Read-Host
        gpg --list-secret-keys "$global:GPG_KEY_ID" 2>&1 > $null
        while ($LASTEXITCODE -ne $global:SUCCESS) {
            Write-Host "GPG Key with ID: $global:GPG_KEY_ID not found. Please re-enter the GPG Key ID"
            Write-Host "The Key ID will look like:     rsa4096/[YOUR-KEY-ID-HERE]"
            gpg --list-secret-keys --keyid-format=long 2> $null
            $global:GPG_KEY_ID = Read-Host
            gpg --list-secret-keys "$global:GPG_KEY_ID" 2>&1 > $null
        }
    }
    return $global:SUCCESS
}

function Update-GPGKeyGithub() {

    Write-UserMessage "Renewing expired GPG Key"

    $Env:GNUPGHOME = (("\$HOME\.gnupg" -replace "\\", "/") -replace ":", "").toLower().TrimEnd("/")
    [Environment]::SetEnvironmentVariable("GNUPGHOME", $Env:GNUPGHOME, [System.EnvironmentVariableTarget]::Machine)

    $get_GPGKeyInfo_result = Get-GPGKeyInfo
    if ($get_GPGKeyInfo_result -eq $global:FAILURE) {
        return $global:FAILURE
    }
    
    git config --global commit.gpgsign true
    git config --global tag.gpgsign true
    git config --global user.signingkey "$global:GPG_KEY_ID"
    git config --global gpg.program "C:\Program Files\Git\usr\bin\gpg.exe".Replace('\','/')

    $passphrase = $(op read "op://Private/Operix Github GPG Key Passphrase/password") 2> $null
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        $passphrase = Read-Host -AsSecureString "GPG Key passphrase not found in 1Password. Please enter it here"
    }

    gpg --dry-run --batch --pinentry-mode loopback --passphrase $passphrase `
        --passwd "$global:GPG_KEY_ID" 2>&1 | Select-String -SimpleMatch -Quiet 'error'
    while ($LASTEXITCODE -ne $global:SUCCESS){
        $passphrase = Read-Host "`nGPG Key passphrase entered was incorrect. Please try again"
        gpg --dry-run --batch --pinentry-mode loopback --passphrase $passphrase `
        --passwd "$global:GPG_KEY_ID" 2>&1 | Select-String -SimpleMatch -Quiet 'error' 2>&1 > $null
    }

    Write-Host "`nRemoving expired key from Github"
    gh gpg-key delete "$global:GPG_KEY_ID" --yes > $null
    
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        Write-Host "Failed to delete GPG Key from Github - are you sure you entered the Key ID of"
        Write-Host "your Operix GPG Key? Please rerun the script and try again.`n$global:USAGE"
        exit(1)
    }
    
    Write-Host "Renewing your GPG Key's expiration date"
    "expire`n120d`nsave`n" | gpg --batch --pinentry-mode loopback `
         --passphrase $passphrase --command-fd 0 --edit-key "$global:GPG_KEY_ID" 2>&1 > $null


    Write-Host "Rotating your GPG Key's passphrase in 1Password`n"
    op item edit "Operix Github GPG Key Passphrase" `
        --vault "Private" `
        --generate-password 2> $null | Write-Host
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        op item create `
            --category password `
            --title "Operix Github GPG Key Passphrase" `
            --vault "Private" `
            --generate-password | Write-Host
    }
    $new_passphrase = $(op read "op://Private/Operix Github GPG Key Passphrase/password" --no-newline)
    "$passphrase`n$new_passphrase`n" | 
    gpg --command-fd 0 --pinentry-mode loopback --change-passphrase "$global:GPG_KEY_ID" 2>&1 > $null

    [string]$gpg_title = Read-Host "Please enter the name for your GPG Key on Github"
    gpg --armor --export "$global:GPG_KEY_ID" | gh gpg-key add -t "$gpg_title" | Write-Host
    if ($LASTEXITCODE -eq $global:SUCCESS) {
        Write-UserMessage "Successfully renewed Github GPG Key"
    } 
    else { 
        Write-Host "Unable to readd your GPG Key to Github. Please enter:"
        Write-Host "gpg --armor --export $global:GPG_KEY_ID"
        Write-Host "and paste the output into the webpage: https://github.com/settings/gpg/new"
    }
    
    $null = Read-Host "When ready, press [Enter/Return] and then paste to enter your GPG Key Passphrase"
    $(op read "op://Private/Operix Github GPG Key Passphrase/password" --no-newline) | Set-Clipboard
    $tmp_input = New-TemporaryFile
    $tmp_output = New-TemporaryFile
    Remove-Item $tmp_output
    gpg --pinentry-mode ask --output "$tmp_output" --sign "$tmp_input" 2>&1 > $null
    Remove-Item "$tmp_input"
    Remove-Item "$tmp_output"
    return $global:SUCCESS

}

function New-GPGKeyGithub() {

    Write-UserMessage "Setting up Github GPG Key w/ 1Password"
    $null = Read-Host "When ready to continue, press [Enter/Return]"
    
    op item edit "Operix Github GPG Key Passphrase" `
            --vault "Private" `
            --generate-password 2> $null | Write-Host
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        op item create `
                --category password `
                --title "Operix Github GPG Key Passphrase" `
                --vault "Private" `
                --generate-password | Write-Host
    }

    Write-Host "Created new Passphrase for Github GPG Key and stored it in 1Password"

    Write-UserMessage "Generating GPG Key"
    $null = Read-Host "To increase entropy, move the mouse when you press [Enter/Return]"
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
    gpg -q --batch --generate-key "$HOME\__gpg_config__.txt"
    Remove-Item "$HOME\__gpg_config__.txt"

    Write-UserMessage "Uploading GPG Key to Github"
    $gpg_title = Read-Host "Enter a title for your Github GPG Key" 

    Get-GPGKeyInfo

    gpg --armor -o "$HOME/__gpg_exported__.txt" --export "$global:GPG_KEY_ID" 2> $null

    gh gpg-key add "$HOME/__gpg_exported__.txt" -t "$gpg_title"
    Remove-Item "$HOME/__gpg_exported__.txt"

    git config --global commit.gpgsign true
    git config --global tag.gpgsign true
    git config --global user.signingkey "$global:GPG_KEY_ID"
    git config --global gpg.program "C:\Program Files\Git\usr\bin\gpg.exe"

    $null = Read-Host "When ready, press [Enter/Return] and then paste to enter your GPG Key Passphrase"
    $(op read "op://Private/Operix Github GPG Key Passphrase/password" --no-newline) | Set-Clipboard

    $tmp_input = New-TemporaryFile
    $tmp_output = New-TemporaryFile
    Remove-Item $tmp_output
    gpg --pinentry-mode ask --output "$tmp_output" --sign "$tmp_input" 2>&1 > $null
    Remove-Item "$tmp_input"
    Remove-Item "$tmp_output"

    Write-UserMessage "Finished setting up Github GPG Key"
    return $global:SUCCESS
}

function New-SSHKeyGithub {

    git config --global core.sshCommand (get-command ssh).Source.Replace('\','/')

    Write-UserMessage "Creating new SSH Key"
    $null = Read-Host "When ready to continue, press [Enter/Return]"
    Write-UserMessage "Setting up Github SSH Key w/ 1Password"
    
    op item edit "Operix Github SSH Key Passphrase" `
            --vault "Private" `
            --generate-password 2> $null | Write-Host
    if ($LASTEXITCODE -ne $global:SUCCESS) {
        op item create `
                --category password `
                --title "Operix Github SSH Key Passphrase" `
                --vault "Private" `
                --generate-password | Write-Host
    }
    
    Write-Host "`nCreated new Passphrase for Github SSH Key and stored it in 1Password"
    $null = Read-Host "When ready to continue, press [Enter/Return]"
    
    New-Item -Path "$HOME" -Name ".ssh" -ItemType "directory" -Force > $null
    $ssh_passphrase = $(op read "op://Private/Operix Github SSH Key Passphrase/password")
    ssh-keygen -t ed25519 -C "$global:GITHUB_EMAIL" `
    -N "$ssh_passphrase" -f "$global:SSH_FILE" | Write-Host

    if (-Not $(Test-Path -Path "$HOME\.ssh\config" -PathType Leaf)) {
        New-Item -Path "$HOME\.ssh\" -Name "config" -ItemType "file" -Value "Host github.com `n`
  AddKeysToAgent yes`n  Hostname github.com`n  IdentityFile $global:SSH_FILE" -Force > $null
    }
    elseif (-Not $(Select-String -Quiet -Pattern "Host github.com" -Path "$HOME\.ssh\config" 2> $null)) {
        Add-Content -Path "$HOME\.ssh\config" `
        -Value "Host github.com `n  AddKeysToAgent yes`n  Hostname github.com`n`  IdentityFile $global:SSH_FILE"
    }
    # Replace the IdentityHost line in ~/.ssh/config with the correct filename
    else {
        $info=$(Select-String -Context 0, 5 -Pattern "Host github.com" -Path "$HOME\.ssh\config")
        $identity_file_line_num = $(Write-Output $info.context.PostContext | Select-String IdentityFile).lineNumber
        $line_num = $info.lineNumber + $identity_file_line_num
        $content = Get-Content "$(Split-Path $global:SSH_FILE -Parent)\config"
        $content[$line_num - 1] = "        IdentityFile $global:SSH_FILE" 
        $content | Set-Content "$(Split-Path $global:SSH_FILE -Parent)\config"
    }
    
    $(op read "op://Private/Operix Github SSH Key Passphrase/password") | Set-Clipboard
    Write-Host "When prompted for the passphrase, simply paste (by right-clicking)"
    Get-Service -Name ssh-agent | Set-Service -Startuptype Automatic
    Invoke-Expression "ssh-agent -s"
    ssh-add "$global:SSH_FILE"
    
    $user_input = Read-UserDecision "Do you currently have an SSH Key item in 1Password? [y/n]"

    if ($user_input -eq "n") {
        Write-Host "`n`nFollow the directions in the link which opens to import an SSH Key to 1Password"
        $substr_sshFile = $global:SSH_FILE.Substring($global:SSH_FILE.length - 24, 24)
        Write-Host "1) Import $substr_sshFile into private key $ESC[1m(without .pub)$ESC[0m"
        Write-Host "2) When prompted for the passphrase, simply paste"
        Write-Host "3) $ESC[1mPlease name the key 'Operix Github SSH Key' in 1Password$ESC[0m"
        $null = Read-Host "Press [Enter/Return] to open link to see full instructions"
        Start-Process "https://developer.1password.com/docs/ssh/manage-k`
eys/?utm_source=google&utm_medium=cpc&utm_campaign=18388341772&utm_content=&u`
tm_term=&gclid=Cj0KCQjwmZejBhC_ARIsAGhCqnee_pNsWDWYhk1LVdXB9PCPnEZ_LF0OIY0iue`
_ZgV9DZtSHml0L3kAaAp5JEALw_wcB&gclsrc=aw.ds#import-an-ssh-key"
        Start-Process -FilePath "$global:ONE_PASSWORD_BIN_PATH" -RedirectStandardOutput "NUL"
        $null = Read-Host "When finished, press [Enter/Return] to continue"
    } else {
        Write-Host "`n`nFollow the directions on 1Password Desktop to update your SSH Key in 1Password"
        Write-Host "`nWhen prompted for the passphrase, simply paste"
        Write-Host "1) Open your $ESC[1m$global:SSH_KEY_NAME$ESC[0m item in 1Password"
        Write-Host "2) Click edit, then 'Replace Private Key', then 'Import a Key File' and select"
        $substr_sshFile = $global:SSH_FILE.Substring($global:SSH_FILE.length - 24, 24)
        Write-Host "$substr_sshFile $ESC[1m(without .pub)$ESC[0m"
        $null = Read-Host "Press [Enter/Return] to open 1Password Desktop"
        Start-Process -FilePath "$global:ONE_PASSWORD_BIN_PATH" -RedirectStandardOutput "NUL"
        $null = Read-Host "When finished, press [Enter/Return] to continue"
    }

    $githubSSHKeyName = Read-Host "Enter a name for your SSH Key on Github"
    gh ssh-key add "$global:SSH_FILE.pub" -t "$githubSSHKeyName" --type authentication

    Write-Host "Now, configure SSO for new SSH Key on Github.com"
    $null = Read-Host "Press [Enter/Return] to open a link to Configure SSO w/ Operix on Github.com"
    Start-Process "https://github.com/settings/keys"
    $null = Read-Host "Press [Enter/Return] when finished"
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
            Write-Error "Must have 1Password Desktop installed to run this script`n. Install it here: https://1password.com/downloads/windows/"
            exit(1)
        } else {
            Write-Host "Checking path entered for 1Password"
            $global:ONE_PASSWORD_BIN_PATH = "$user_input"
        }
    }

    Invoke-Expression 'git --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        $env:Path += ";C:\Program Files\Git\cmd"
        Invoke-Expression 'git --version > $null; $succeeded = $?' 2> $null
        if (-Not $succeeded) {
            Write-Error "Error: Must have git bash installed. Install it here: https://git-scm.com/download/win"
            exit(1)
        } else {
            Write-Host "Adding C:\Program Files\Git\cmd to PATH system environment variable for git"
            [Environment]::SetEnvironmentVariable("Path", "$env:Path", [System.EnvironmentVariableTarget]::Machine)
        }
    }

    Invoke-Expression 'gpg --version > $null; $succeeded = $?' 2> $null
    if (-Not $succeeded) {
        $env:Path += ";C:\Program Files\Git\usr\bin"
        [Environment]::SetEnvironmentVariable("Path", "$env:Path", [System.EnvironmentVariableTarget]::Machine)
        Write-Host "Adding C:\Program Files\Git\usr\bin to PATH system environment variable for gpg"
    }

    Write-Host "Please login to Github CLI, and reauthenticate even if already logged in"
    Write-Host "Please ${ESC}[1mdo not${ESC}[0m generate a new SSH key to add to your Github account"
    Write-Host "Select 'Skip' instead"
    
    gh auth login -p ssh -h github.com -s admin:public_key,admin:ssh_signing_key,admin:gpg_key -w
    gh config set -h github.com git_protocol ssh

    Write-Host "Signing in to 1Password CLI, please allow access, login, or configure if necessary"
    $is_signed_in = Get-SignedInStatus
    if ($is_signed_in -ne $global:SUCCESS) {
        Invoke-SignIn
    }

    Write-UserMessage "Prerequisites satisfied"
}

function main() {

    # Write-UserMessage "Welcome to the key-rotating script"
    # Confirm-Prereqs

    # $remove_SSHKeyGithub_result = Remove-SSHKeyGithub
    # if ($remove_SSHKeyGithub_result -eq $global:SUCCESS) {
    #     $global:SUMMARY = $global:SUMMARY + "Successfully deleted SSH Key`n"
    # }
    # $new_SSHKeyGithub_result = New-SSHKeyGithub
    # if ($new_SSHKeyGithub_result -eq $global:SUCCESS) {
    #     $global:SUMMARY = $global:SUMMARY + "Successfully created a new SSH Key`n"
    # }

    # $update_GPGKeyGithub_result = Update-GPGKeyGithub
    # if ($update_GPGKeyGithub_result -eq $global:SUCCESS) {
    #     $global:SUMMARY = $global:SUMMARY + "Successfully renewed GPG Key`n"
    # } else {
    #     Write-Host "Generating new GPG Key"
    #     $global:GITHUB_EMAIL = Read-Host "Please enter your Github email"
    #     $global:FIRST_NAME = Read-Host "`nPlease enter your first name"
    #     $global:LAST_NAME = Read-Host "`nPlease enter your last name"
    #     $new_GPGKeyGithub_result = New-GPGKeyGithub
    #     if ($new_GPGKeyGithub_result -eq $global:SUCCESS) {
    #         $global:SUMMARY = $global:SUMMARY + "Successfully created a GPG Key`n"
    #     }
    # }
    

    # Write-UserMessage "Summary"
    # Write-Host "$global:SUMMARY"
    # Write-Host "Note: The keys created must be rotated in 120 days, so on"
    # (Get-Date).AddDays(120)
    Write-UserMessage "This script is deprecated please see https://inspirezone.tech/using-gpg-keys-on-github to rotate your gpg key"
}

if ($args.Length -ne 1) {
    Write-Error "This script must be specified with 1 command line argument.`n$global:USAGE"
    Exit
} else {
    $global:GITHUB_EMAIL = $args[0]
    main
}
