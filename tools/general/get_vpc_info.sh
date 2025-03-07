#!/bin/bash

# Check if VPC ID is provided as an argument
if [ -z "$1" ]; then
  echo "Usage: $0 <vpc-id>"
  exit 1
fi

VPC_ID=$1

# Create an output file (optional: customize the file name or path)
OUTPUT_FILE="vpc_info_${VPC_ID}.yaml"

# Clear or create the output file
> $OUTPUT_FILE

echo "Fetching VPC information for VPC ID: $VPC_ID"

# Get VPC information
echo "VPC Information:" >> $OUTPUT_FILE
aws ec2 describe-vpcs --vpc-ids $VPC_ID --output yaml >> $OUTPUT_FILE

# Get Subnet information
echo -e "\nSubnet Information:" >> $OUTPUT_FILE
aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Route Tables
echo -e "\nRoute Table Information:" >> $OUTPUT_FILE
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Internet Gateway
echo -e "\nInternet Gateway Information:" >> $OUTPUT_FILE
aws ec2 describe-internet-gateways --filters "Name=attachment.vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get NAT Gateways
echo -e "\nNAT Gateway Information:" >> $OUTPUT_FILE
aws ec2 describe-nat-gateways --filter "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Network ACLs
echo -e "\nNetwork ACL Information:" >> $OUTPUT_FILE
aws ec2 describe-network-acls --filters "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Security Groups
echo -e "\nSecurity Group Information:" >> $OUTPUT_FILE
aws ec2 describe-security-groups --filters "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get VPC Peering Connections
echo -e "\nVPC Peering Connection Information:" >> $OUTPUT_FILE
aws ec2 describe-vpc-peering-connections --filters "Name=requester-vpc-info.vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get DHCP Option Set
echo -e "\nDHCP Option Set Information:" >> $OUTPUT_FILE
aws ec2 describe-dhcp-options --filters "Name=association.vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Elastic IPs (EIPs)
echo -e "\nElastic IP Information:" >> $OUTPUT_FILE
aws ec2 describe-addresses --filters "Name=domain,Values=vpc" --output yaml >> $OUTPUT_FILE

# Get VPC Endpoints
echo -e "\nVPC Endpoint Information:" >> $OUTPUT_FILE
aws ec2 describe-vpc-endpoints --filters "Name=vpc-id,Values=$VPC_ID" --output yaml >> $OUTPUT_FILE

# Get Classic Load Balancers
echo -e "\nClassic Load Balancer Information:" >> $OUTPUT_FILE
aws elb describe-load-balancers --query "LoadBalancerDescriptions[?VPCId=='$VPC_ID']" --output yaml >> $OUTPUT_FILE

# Get Application/Network Load Balancers (ALB/NLB)
echo -e "\nApplication/Network Load Balancer Information:" >> $OUTPUT_FILE
aws elbv2 describe-load-balancers --query "LoadBalancers[?VpcId=='$VPC_ID']" --output yaml >> $OUTPUT_FILE

echo "Information retrieval completed. Output saved to $OUTPUT_FILE"
