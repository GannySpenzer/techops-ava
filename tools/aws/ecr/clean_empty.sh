#!/bin/bash
# make sure you are logged into the aws account you want to clean up

AWS_REGION="us-east-1"
ECR_REPOSITORY="" # Enter the ECR repository name

empty_tagged_images=$(aws ecr list-images \
  --region $AWS_REGION \
  --repository-name $ECR_REPOSITORY \
  --filter "tagStatus=UNTAGGED" \
  --query 'imageIds[*]' \
  --output json)

if [[ "$empty_tagged_images" == "[]" ]]; then
    echo "No untagged images found in the repository."
    exit 0
fi

delete_in_batches() {
  images=$1
  batch_size=100
  total_images=$(echo "$images" | jq '. | length')
  
  for (( i=0; i<$total_images; i+=$batch_size )); do
    image_batch=$(echo "$images" | jq ".[$i:$((i+batch_size))]")
    echo "Deleting images from index $i to $((i+batch_size))..."
    aws ecr batch-delete-image \
      --region $AWS_REGION \
      --repository-name $ECR_REPOSITORY \
      --image-ids "$image_batch" > /dev/null
  done
}

delete_in_batches "$empty_tagged_images"

echo "Untagged images deleted successfully."