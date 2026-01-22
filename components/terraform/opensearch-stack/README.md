# OpenSearch Stack Component

This Terraform component deploys a complete OpenSearch-based data pipeline infrastructure.

## Architecture

```
RDS (existing) 
  ↓
ECS Cluster 1 (Debezium service) 
  ↓
Kinesis Data Stream 
  ↓
Flink (transformation) 
  ↓
DynamoDB 
  ↓
OpenSearch 
  ↓
ECS Cluster 2 (Search API service) 
  ↓
Internal ALB 
  ↓
API Gateway (VPC Link) 
  ↓
Frontend (existing)
```

## Resources Created

### Core Services
- **OpenSearch Domain**: Managed OpenSearch cluster for search and analytics
- **DynamoDB Table**: Staging data storage
- **Kinesis Data Stream**: Real-time data streaming
- **Flink Application**: Data transformation (AWS Managed Flink)

### Compute
- **ECS Cluster 1**: Debezium connector for CDC from RDS
- **ECS Cluster 2**: Search API service
- **Application Load Balancer**: Internal ALB for Search API
- **API Gateway**: Public API with VPC Link to internal ALB

### Storage
- **S3 Buckets**:
  - Flink configuration files
  - RDS credential scripts
- **ECR Repositories**: Docker images for Debezium and Search API

### Security
- **Security Groups**: For OpenSearch, ECS, ALB, Flink, VPC Endpoints
- **IAM Roles**: ECS execution, task roles, Flink role
- **Secrets Manager**: RDS credentials, OpenSearch master password

### Networking
- **Subnets**: Private and public subnets (created)
- **VPC Endpoints**: ECR, S3, Kinesis, Secrets Manager, CloudWatch Logs

### Monitoring
- **CloudWatch Log Groups**: For all services
- **CloudWatch Alarms**: CPU, iterator age, service health

## Usage

### 1. Update Subnet CIDRs

Edit `stacks/ue1-opensearch-dev.yaml` and provide actual subnet CIDR blocks:

```yaml
private_subnet_cidrs:
  - "11.0.10.0/24"  # Replace with actual CIDR
  - "11.0.11.0/24"  # Replace with actual CIDR
public_subnet_cidrs:
  - "11.0.20.0/24"  # Replace with actual CIDR
```

### 2. Build and Push Docker Images

```bash
# Build Debezium image
docker build -t opx-eus1-opensearch-debezium:latest ./debezium

# Build Search API image
docker build -t opx-eus1-opensearch-search-api:latest ./search-api

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 630232151802.dkr.ecr.us-east-1.amazonaws.com

# Tag and push
docker tag opx-eus1-opensearch-debezium:latest 630232151802.dkr.ecr.us-east-1.amazonaws.com/opx-eus1-opensearch-debezium:latest
docker push 630232151802.dkr.ecr.us-east-1.amazonaws.com/opx-eus1-opensearch-debezium:latest

docker tag opx-eus1-opensearch-search-api:latest 630232151802.dkr.ecr.us-east-1.amazonaws.com/opx-eus1-opensearch-search-api:latest
docker push 630232151802.dkr.ecr.us-east-1.amazonaws.com/opx-eus1-opensearch-search-api:latest
```

### 3. Upload Flink Application JAR

```bash
# Upload Flink application JAR to S3
aws s3 cp flink-app.jar s3://opx-eus1-opensearch-flink-config/flink-app.jar
```

### 4. Set RDS Credentials in Secrets Manager

```bash
# Create secret with actual RDS credentials
aws secretsmanager put-secret-value \
  --secret-id opx-eus1-opensearch-rds-credentials \
  --secret-string '{"username":"actual_username","password":"actual_password"}'
```

### 5. Deploy with Atmos

```bash
# Initialize
atmos terraform init opensearch-stack -s ue1-opensearch-dev

# Plan
atmos terraform plan opensearch-stack -s ue1-opensearch-dev

# Apply
atmos terraform apply opensearch-stack -s ue1-opensearch-dev
```

## Outputs

- `opensearch_domain_endpoint`: OpenSearch domain endpoint
- `api_gateway_endpoint`: Public API Gateway endpoint
- `alb_dns_name`: Internal ALB DNS name
- `kinesis_stream_name`: Kinesis stream name
- `dynamodb_table_name`: DynamoDB table name

## Notes

- **Single AZ Deployment**: Currently configured for single AZ (us-east-1a)
- **Internal ALB**: ALB is internal and accessed via API Gateway VPC Link
- **VPC Endpoints**: Enabled to reduce data transfer costs and latency
- **ECR Scanning**: Enabled with AWS Inspector for image vulnerability scanning
- **Naming Convention**: `opx-eus1-{resource}-dev`

## TODO

- [ ] Provide actual subnet CIDR blocks
- [ ] Build and push Docker images to ECR
- [ ] Upload Flink application JAR to S3
- [ ] Set actual RDS credentials in Secrets Manager
- [ ] Configure RDS credential fetch script in S3
- [ ] Test end-to-end data flow
