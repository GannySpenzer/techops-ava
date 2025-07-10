#!/bin/bash
# Script to delete an AWS Secrets Manager secret without recovery window

if [ $# -lt 2 ]; then
  echo "Usage: $0 <secret-id> <region> [force-delete]"
  echo "  secret-id: The name or ARN of the secret to delete"
  echo "  region: AWS region (e.g., us-east-1)"
  echo "  force-delete: Use 'true' to force delete without recovery window"
  exit 1
fi

SECRET_ID="$1"
REGION="$2"
FORCE_DELETE="${3:-false}"

echo "Attempting to delete secret: $SECRET_ID in region: $REGION"

if aws secretsmanager describe-secret --secret-id "$SECRET_ID" --region "$REGION" 2>/dev/null; then
  echo "Secret exists, proceeding with deletion..."
  
  if [ "$FORCE_DELETE" = "true" ]; then
    echo "Force deleting secret without recovery window..."
    aws secretsmanager delete-secret \
      --secret-id "$SECRET_ID" \
      --force-delete-without-recovery \
      --region "$REGION"
    
    echo "Secret deleted successfully without recovery window."
  else
    echo "Deleting secret with default recovery window..."
    aws secretsmanager delete-secret \
      --secret-id "$SECRET_ID" \
      --region "$REGION"
    
    echo "Secret scheduled for deletion with recovery window."
  fi
  
  exit 0
else
  echo "Secret doesn't exist or you don't have permissions to access it."
  exit 0 
fi
