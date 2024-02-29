#!/bin/bash

# # Variables
REPOSITORY_NAMES=(tt300 tt100 hub ssc ssc100 ops)
export AWS_REGION="us-east-1"
export IMAGE_TAG="cchenard-localstack-vcent"

export REPOSITORY_NAME="tt300"

count_ecr_images() {
  local repository_name="$1"
  local region="$2"

  if [[ -z "$repository_name" || -z "$region" ]]; then
    echo "Usage: count_ecr_images <repository-name> <aws-region>"
    return 1
  fi

  # Counting the number of images in the ECR repository
  local image_count
  image_count=$(aws ecr describe-images --repository-name "$repository_name" --region "$region" --query 'imageDetails[*]' --output json | jq '. | length')
  
  echo "The number of images in the ECR repository '$repository_name' is: $image_count"
}


aws ecr describe-images --repository-name "$repo_name" --region "$AWS_REGION" \
        --query 'imageDetails[?imageTags=='\"$IMAGE_TAG\"'].imageDigest' \
        --output json | jq '[.[] | {imageDigest: .}]'

batch_delete_images() {
    local repo_name="$1"
    json=$(aws ecr describe-images --repository-name "$repo_name" --region "$AWS_REGION" \
        --query 'imageDetails[?imageTags=="\"'$IMAGE_TAG'\""].imageDigest' \
        --output json | jq '[.[] | {imageDigest: .}]')
    # Calculate the number of chunks needed (100 items per chunk)

    total_items=$(echo $json | jq '. | length')
    echo $total_items

    chunks=$((total_items / 100 + (total_items % 100 > 0 ? 1 : 0)))

    # Loop through each chunk and call batch-delete-image
    for ((i=0; i<chunks; i++)); do
        # Extracting the chunk of 100 items
        json_chunk=$(echo $json | jq ".[(${i} * 100) : ((${i} + 1) * 100)]")
        
        # Delete the images in the current chunk
        echo "Deleting images in chunk $i"
        aws ecr batch-delete-image --repository-name "$repo_name" --region "$AWS_REGION" --image-ids "$json_chunk" > /dev/null
    done
}


for REPOSITORY_NAME in "${REPOSITORY_NAMES[@]}"; do
  count_ecr_images "$REPOSITORY_NAME" "$AWS_REGION" > "$REPOSITORY_NAME"_repo_image_count_before.txt
done

for REPOSITORY_NAME in "${REPOSITORY_NAMES[@]}"; do
    echo "Deleting images with tag \"$IMAGE_TAG\" in repository: $REPOSITORY_NAME"
    batch_delete_images "$REPOSITORY_NAME" &
done
wait

for REPOSITORY_NAME in "${REPOSITORY_NAMES[@]}"; do
  count_ecr_images "$REPOSITORY_NAME" "$AWS_REGION" > "$REPOSITORY_NAME"_repo_image_count_after.txt
done