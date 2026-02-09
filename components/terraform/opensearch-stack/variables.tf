
variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string
}

variable "nat_gateway_id" {
  description = "NAT Gateway ID for private subnet internet access"
  type        = string
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = []
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "opensearch_version" {
  type    = string
  default = "OpenSearch_2.11"
}

variable "opensearch_instance_type" {
  type    = string
  default = "t3.small.search"
}

variable "opensearch_instance_count" {
  type    = number
  default = 1
}

variable "opensearch_ebs_volume_size" {
  type    = number
  default = 20
}

variable "opensearch_dedicated_master_enabled" {
  type    = bool
  default = false
}

variable "opensearch_dedicated_master_type" {
  type    = string
  default = "t3.small.search"
}

variable "opensearch_dedicated_master_count" {
  type    = number
  default = 0
}

variable "opensearch_zone_awareness_enabled" {
  type    = bool
  default = false
}

variable "dynamodb_table_name" {
  type    = string
  default = "opensearch-staging"
}

variable "dynamodb_billing_mode" {
  type    = string
  default = "PAY_PER_REQUEST"
}

variable "dynamodb_read_capacity" {
  type    = number
  default = 5
}

variable "dynamodb_write_capacity" {
  type    = number
  default = 5
}

variable "kinesis_shard_count" {
  type    = number
  default = 1
}

variable "kinesis_retention_period" {
  type    = number
  default = 24
}

variable "flink_runtime_environment" {
  type    = string
  default = "FLINK-1_18"
}

variable "flink_parallelism" {
  type    = number
  default = 1
}

variable "flink_parallelism_per_kpu" {
  type    = number
  default = 1
}

variable "enable_flink_application" {
  type        = bool
  default     = false
  description = "Enable Flink application (requires flink-app.jar in S3 bucket)"
}

variable "debezium_image" {
  type = string
}

variable "debezium_cpu" {
  type    = number
  default = 512
}

variable "debezium_memory" {
  type    = number
  default = 1024
}

variable "debezium_desired_count" {
  type    = number
  default = 1
}

variable "search_api_image" {
  type = string
}

variable "search_api_cpu" {
  type    = number
  default = 512
}

variable "search_api_memory" {
  type    = number
  default = 1024
}

variable "search_api_desired_count" {
  type    = number
  default = 2
}

variable "background_job_image" {
  type = string
}

variable "background_job_cpu" {
  type    = number
  default = 256
}

variable "background_job_memory" {
  type    = number
  default = 1024
}

variable "background_job_desired_count" {
  type    = number
  default = 1
}

variable "rds_endpoint" {
  type = string
}

variable "rds_security_group_id" {
  type = string
}

variable "rds_database_name" {
  type = string
}

variable "alb_health_check_path" {
  type    = string
  default = "/health"
}

variable "log_retention_days" {
  type    = number
  default = 7
}

variable "flink_config_bucket_name" {
  type    = string
  default = "flink-config"
}

variable "rds_script_bucket_name" {
  type    = string
  default = "rds-scripts"
}

variable "ecr_repository_names" {
  type    = list(string)
  default = ["debezium", "search-api"]
}

variable "rds_secret_name" {
  type    = string
  default = "rds-credentials"
}

variable "enable_vpc_endpoints" {
  type    = bool
  default = true
}

variable "enable_ecr_scanning" {
  type    = bool
  default = true
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "iam_roles" {
  description = "IAM roles configuration"
  type = map(object({
    role_name   = string
    description = string
    customer_managed_policies = map(object({
      name        = string
      description = string
      policy      = string
    }))
    max_session_duration = number
  }))
  default = {}
}
