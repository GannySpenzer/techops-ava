#!/bin/bash

# delete all directories from the directories list

# You must uncomment one of the blocks below to use this script

# bucket_name="techtoolsmb"
# directories=()
# basedir="smb_account_data"

# bucket_name="techtool"
# directories=()
# basedir="account_data"

# Loop through each directory name in the array
for dir in "${directories[@]}"; do
    if aws s3 ls "s3://${bucket_name}/$basedir/${dir}/" > /dev/null 2>&1; then
        echo "Deleting $dir"
        aws s3 rm "s3://${bucket_name}/$basedir/${dir}/" --recursive --quiet
    else
        echo "Not found: $dir"
    fi
done