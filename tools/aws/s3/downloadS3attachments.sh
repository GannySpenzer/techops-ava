#!/bin/bash

# IMPORTANT: Run this script for the "Devops" EC2 instance in the production account.
# if you run this from your local machine, it will take much longer due to download and upload times over the network

# This script will create a directory for each account company id and year specified, download all attachments, zip them up, and push to a public S3 bucket

# make the account_company_name the actual company name so it is distinguishable in S3. 
# Do not use spaces in the name
account_company_name=""
#space separated list of account ids. no quotes
account_ids=()
#space separated list of years. no quotes
years=()

num_cores=$(nproc)
cores_to_use=$((num_cores / 2))

# make a directory for the company name and cd into it
mkdir -p $account_company_name
cd $account_company_name

# loop through the individual accounts
for account in "${account_ids[@]}"; do
    echo "making directories for account_id $account and downloading files"
    for year in "${years[@]}"; do
        mkdir -p $account/$year
        # cp all files for the account and year, but exclude cache and metadata files. also flatten the directory structure to put everything
        # for a given year into a single directory for the customer
        echo "starting copy of $account/$year/"
        s5cmd cp --exclude "*r_w*" --flatten "s3://techtool/account_data/$account/content/$year/*" $account/$year/ > /dev/null
        # zip up the files by account and year
        echo "zipping up ${account}_${year}"
        tar -cf - $account/$year/ | pigz -p$cores_to_use > ${account}_${year}.tar.gz
        # push to S3
        echo "Uploading ${account}_${year}.tar.gz to s3://media.ifscore.com/$account_company_name/"
        s5cmd cp --concurrency 1000 ${account}_${year}.tar.gz "s3://media.ifscore.com/$account_company_name/"
        echo "Finished uploading ${account}_${year}.tar.gz to s3://media.ifscore.com/$account_company_name/"
        #clean up folders but leave zips for now
        rm -rf $account/$year/
    done
done