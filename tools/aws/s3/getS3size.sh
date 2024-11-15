#!/bin/bash

# calculates the total size of all objects for companies to be deleted

# You must uncomment one of the blocks below to use this script

# bucket="techtoolsmb"
# directories=()
# basedir="smb_account_data"

# bucket="techtool"
# directories=()
# basedir="account_data"

# Conversion factor for MB and GB
MB=$((1024 * 1024))
GB=$((1024 * 1024 * 1024))

# Loop through each directory and get the total size
for dir in "${directories[@]}"; do
  size=$(aws s3api list-objects --bucket "$bucket" --prefix "$basedir/$dir" --output json \
    --query "[sum(Contents[].Size)]" --profile prod| jq 'add')

  # Ensure $size is a valid integer
  if [[ -z "$size" || "$size" == "null" ]]; then
    size=0
  fi

  # Add size to total
  total_size=$((total_size + size))
  
    # Convert size to MB or GB
  if [ "$size" -ge "$GB" ]; then
    size_gb=$(echo "scale=2; $size / $GB" | bc)
    echo "Size of $dir: $size_gb GB"
  else
    size_mb=$(echo "scale=2; $size / $MB" | bc)
    echo "Size of $dir: $size_mb MB"
  fi

  # Convert and display total size in MB or GB
  if [ "$total_size" -ge "$GB" ]; then
    total_size_gb=$(echo "scale=2; $total_size / $GB" | bc)
    echo "Total size of all directories: $total_size_gb GB"
  else
    total_size_mb=$(echo "scale=2; $total_size / $MB" | bc)
    echo "Total size of all directories: $total_size_mb MB"
  fi

done
