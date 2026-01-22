# Module Variables
# Note: name, tags, and context are provided by context.tf

# VPC Variables
variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
}

variable "availability_zones" {
  description = "List of availability zones for subnets"
  type        = list(string)
}

# OpenSearch Variables
variable "opensearch_version" {
  description = "OpenSearch version"
  type        = string
}

variable "opensearch_instance_type" {
  description = "OpenSearch instance type"
  type        = string
}

variable "opensearch_instance_count" {
  description = "Number of OpenSearch data instances"
  type        = number
}

variable "opensearch_ebs_volume_size" {
  description = "EBS volume size for OpenSearch"
  type        = number
}

variable "opensearch_dedicated_master_enabled" {
  description = "Enable dedicated master nodes"
  type        = bool
  default     = false
}

variable "opensearch_dedicated_master_type" {
  description = "Dedicated master node instance type"
  type        = string
  default     = "t3.small.search"
}

variable "opensearch_dedicated_master_count" {
  description = "Number of dedicated master nodes"
  type        = number
  default     = 0
}

variable "opensearch_zone_awareness_enabled" {
  description = "Enable zone awareness (multi-AZ)"
  type        = bool
  default     = false
}


# DynamoDB Variables
variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  type        = string
}

variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode"
  type        = string
}

variable "dynamodb_read_capacity" {
  description = "DynamoDB read capacity"
  type        = number
}

variable "dynamodb_write_capacity" {
  description = "DynamoDB write capacity"
  type        = number
}

# Kinesis Variables
variable "kinesis_shard_count" {
  description = "Kinesis shard count"
  type        = number
}

variable "kinesis_retention_period" {
  description = "Kinesis retention period"
  type        = number
}

# Flink Variables
variable "flink_runtime_environment" {
  description = "Flink runtime environment"
  type        = string
}

variable "flink_parallelism" {
  description = "Flink parallelism"
  type        = number
}

variable "flink_parallelism_per_kpu" {
  description = "Flink parallelism per KPU"
  type        = number
}

# ECS Variables
variable "debezium_image" {
  description = "Debezium Docker image"
  type        = string
}

variable "debezium_cpu" {
  description = "Debezium CPU"
  type        = number
}

variable "debezium_memory" {
  description = "Debezium memory"
  type        = number
}

variable "debezium_desired_count" {
  description = "Debezium desired count"
  type        = number
}

variable "search_api_image" {
  description = "Search API Docker image"
  type        = string
}

variable "search_api_cpu" {
  description = "Search API CPU"
  type        = number
}

variable "search_api_memory" {
  description = "Search API memory"
  type        = number
}

variable "search_api_desired_count" {
  description = "Search API desired count"
  type        = number
}

# RDS Variables
variable "rds_endpoint" {
  description = "RDS endpoint"
  type        = string
}

variable "rds_security_group_id" {
  description = "RDS security group ID"
  type        = string
}

variable "rds_database_name" {
  description = "RDS database name"
  type        = string
}

# ALB Variables
variable "alb_internal" {
  description = "Whether ALB is internal"
  type        = bool
}

variable "alb_health_check_path" {
  description = "ALB health check path"
  type        = string
}

# API Gateway Variables
variable "api_gateway_name" {
  description = "API Gateway name"
  type        = string
}

variable "api_gateway_stage_name" {
  description = "API Gateway stage name"
  type        = string
}

# CloudWatch Variables
variable "log_retention_days" {
  description = "Log retention days"
  type        = number
}

# S3 Variables
variable "flink_config_bucket_name" {
  description = "Flink config bucket name"
  type        = string
}

variable "rds_script_bucket_name" {
  description = "RDS script bucket name"
  type        = string
}

# ECR Variables
variable "ecr_repository_names" {
  description = "ECR repository names"
  type        = list(string)
}

# Secrets Manager Variables
variable "rds_secret_name" {
  description = "RDS secret name"
  type        = string
}

# VPC Endpoints
variable "enable_vpc_endpoints" {
  description = "Enable VPC endpoints"
  type        = bool
}

# Inspector
variable "enable_ecr_scanning" {
  description = "Enable ECR scanning"
  type        = bool
}
