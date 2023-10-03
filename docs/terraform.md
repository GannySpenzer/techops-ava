# Using Terraform with Atmos

## Configure AWS Cli
You will need to configure the cli to use SSO for each AWS account. For each account do the following steps.
1. In a terminal run the configure command; `aws configure sso`
   
    a. 
    ```
        aws configure sso
        SSO session name (Recommended):<first initial last name>-sso-<account_name> # e.g. 'cchenard-sso-dev'
        SSO start URL [None]: https://d-9067ab529b.awsapps.com/start
        SSO region [None]: us-east-1
        SSO registration scopes [None]: sso:account:access
    ```
    b. A window will open in your browser to confirm your OTP. 
    
    ![!\[alt text\](sso-auth-code.png "Auth code")](assets/sso-auth-code.png)
    
    Press accept on each window.
    
    c. Then the terminal will prompt you to select an account to link your session to. Choose the account that you named your session after e.g. dev

    ![!\[alt text\](sso-auth-account-choice.png "Auth account choice")](assets/sso-auth-account-choice.png)

    d. Next it will prompt you to choose a role. Choose 'AdministratorAccess' for devops, developers choose 'k8s-deployer' for deploying terraform.

    ![!\[alt text\](sso-auth-role-choice.png "Auth role choice")](assets/sso-auth-role-choice.png)
    
    e. Next enter for 'us-east-1' for CLI default client Region [us-east-1]:
    f. Next press enter to accept default output format.
    g. Next for 
    `CLI profile name [AdministratorAccess-630232151802]:` 
    It should be the following format \<firstInitialLastname-sso-accountName\> e.g. `cchenard-sso-prod`

2. Once your profile is configured you can login to that account using `aws sso login --profile <your-profile-name>`
You will be authenticated for 12 hours.  After which you will have to re run the login command.

# Deploying terraform components with Atmos
1. Build the atmos linux image for your machines architechture. 
    a. For intel 
    ```
        make buildi
    ```
    b. For arm (M1, M2)
    ```
        make builda
    ```
2. Once the image has been build run it with your respective image
    a. For intel 
    ```
        make run-i
    ```
    b. For arm 
    ```
        make run-a
    ```
3. Deploying a component

    a. `atmos terraform apply <component-name> -s <stack>`.  
    E.g. deploying github-runner to dev `atmos terraform apply github-runner -s ue1-dev`