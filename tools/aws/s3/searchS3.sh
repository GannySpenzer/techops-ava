#!/bin/bash

# searches a bucket to see if a directory (an account) exists

# You must uncomment one of the blocks below to use this script

# bucket_name="techtoolsmb"
# directories=()
# basedir="smb_account_data"

# bucket_name="techtool"
# directories=()
# basedir="account_data"

# Loop through each directory name in the array
for dir in "${directories[@]}"; do

    aws s3 ls "s3://${bucket_name}/$basedir/${dir}/" --profile prod > /dev/null 2>&1

    # Check if the directory/account exists by checking the exit code of the last command
    if [ $? -eq 0 ]; then
        echo "Found: $dir"
    fi
done