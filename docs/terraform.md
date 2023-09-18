# Using Terraform with Atmos

## Configure AWS Cli
1. Add the default-cicd profile to your aws config file.  
    Run the cmd below in your terminal
 ```
    echo \
    "
    [profile default-cicd1] 
    region = us-east-1
    output = json" >> ~/.aws/config
```
Next you need to add the access keys to your aws credentials file. Log into the aws console in ifsproduction account and go to the default-cicd [IAM user](https://us-east-1.console.aws.amazon.com/iamv2/home?region=us-east-1#/users/details/default-cicd?section=security_credentials). Go to "Access keys" and click "Create Access Key" Select 'other' for use case. Click 'next' and set the description as "your_name_cicd_keys", then click 'Create access key'/

Once you have the access keys copy them to the command below and run it to save to your credentials file.
```
    echo \
    "
    [default-cicd]
    aws_access_key_id = <access_id>
    aws_secret_access_key = <access_id>" >> ~/.aws/credentials
```

# Deploying terraform components with Atmos
1. Build the atmos linux image for your machines arch. 
    a. For intel 
    ```
        make buildi
    ```
    b. For arm 
    ```
        make builda
    ```
2. Once the image has been build run it with your respective image
    a. For intel 
    ```
        make run-intel
    ```
    b. For arm 
    ```
        make run-arm
    ```