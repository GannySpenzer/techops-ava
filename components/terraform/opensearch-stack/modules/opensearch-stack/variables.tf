
variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "nat_gateway_id" {
  description = "NAT Gateway ID for private subnet internet access"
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

variable "opensearch_ebs_volume_type" {
  description = "EBS volume type for OpenSearch"
  type        = string
  default     = "gp3"
}

variable "opensearch_ebs_iops" {
  description = "IOPS for OpenSearch EBS volume"
  type        = number
  default     = 3000
}

variable "opensearch_ebs_throughput" {
  description = "Throughput for OpenSearch EBS volume (MB/s)"
  type        = number
  default     = 125
}

variable "opensearch_encrypt_at_rest" {
  description = "Enable encryption at rest for OpenSearch"
  type        = bool
  default     = true
}

variable "opensearch_node_to_node_encryption" {
  description = "Enable node-to-node encryption for OpenSearch"
  type        = bool
  default     = true
}

variable "opensearch_enforce_https" {
  description = "Enforce HTTPS for OpenSearch"
  type        = bool
  default     = true
}

variable "opensearch_tls_security_policy" {
  description = "TLS security policy for OpenSearch"
  type        = string
  default     = "Policy-Min-TLS-1-2-2019-07"
}

variable "opensearch_advanced_security_enabled" {
  description = "Enable advanced security options for OpenSearch"
  type        = bool
  default     = true
}

variable "opensearch_internal_user_database_enabled" {
  description = "Enable internal user database for OpenSearch"
  type        = bool
  default     = true
}

variable "opensearch_master_user_name" {
  description = "Master username for OpenSearch"
  type        = string
  default     = "admin"
}

variable "opensearch_domain_name" {
  description = "OpenSearch domain name"
  type        = string
  default     = null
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

variable "sqs_delay_seconds" {
  description = "SQS delay seconds"
  type        = number
  default     = 0
}

variable "sqs_max_message_size" {
  description = "SQS max message size"
  type        = number
  default     = 262144
}

variable "sqs_message_retention_seconds" {
  description = "SQS message retention seconds"
  type        = number
  default     = 1209600
}

variable "sqs_receive_wait_time_seconds" {
  description = "SQS receive wait time seconds"
  type        = number
  default     = 20
}

variable "sqs_visibility_timeout_seconds" {
  description = "SQS visibility timeout seconds"
  type        = number
  default     = 300
}

variable "sqs_max_receive_count" {
  description = "SQS max receive count for DLQ"
  type        = number
  default     = 3
}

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

variable "dynamodb_ttl_enabled" {
  description = "Enable TTL for DynamoDB"
  type        = bool
  default     = true
}

variable "dynamodb_ttl_attribute" {
  description = "TTL attribute name for DynamoDB"
  type        = string
  default     = "ttl"
}

variable "dynamodb_point_in_time_recovery" {
  description = "Enable point-in-time recovery for DynamoDB"
  type        = bool
  default     = true
}

variable "dynamodb_server_side_encryption" {
  description = "Enable server-side encryption for DynamoDB"
  type        = bool
  default     = true
}

variable "kinesis_stream_mode" {
  description = "Kinesis stream mode (PROVISIONED or ON_DEMAND)"
  type        = string
  default     = "ON_DEMAND"
}

variable "kinesis_shard_count" {
  description = "Kinesis shard count (only for PROVISIONED mode)"
  type        = number
  default     = null
}

variable "kinesis_retention_period" {
  description = "Kinesis retention period in hours"
  type        = number
}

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

variable "enable_flink_application" {
  description = "Enable Flink application (requires flink-app.jar in S3 bucket)"
  type        = bool
  default     = false
}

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

variable "background_job_image" {
  description = "Background job Docker image"
  type        = string
}

variable "background_job_cpu" {
  description = "Background job CPU"
  type        = number
}

variable "background_job_memory" {
  description = "Background job memory"
  type        = number
}

variable "background_job_desired_count" {
  description = "Background job desired count"
  type        = number
}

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

variable "alb_health_check_path" {
  description = "ALB health check path"
  type        = string
}

variable "alb_enable_http2" {
  description = "Enable HTTP/2 for ALB"
  type        = bool
  default     = true
}

variable "alb_enable_deletion_protection" {
  description = "Enable deletion protection for ALB"
  type        = bool
  default     = false
}

variable "alb_target_group_deregistration_delay" {
  description = "ALB target group deregistration delay"
  type        = number
  default     = 30
}

variable "alb_health_check_enabled" {
  description = "Enable health check for ALB target groups"
  type        = bool
  default     = true
}

variable "alb_health_check_healthy_threshold" {
  description = "ALB health check healthy threshold"
  type        = number
  default     = 2
}

variable "alb_health_check_unhealthy_threshold" {
  description = "ALB health check unhealthy threshold"
  type        = number
  default     = 2
}

variable "alb_health_check_timeout" {
  description = "ALB health check timeout"
  type        = number
  default     = 5
}

variable "alb_health_check_interval" {
  description = "ALB health check interval"
  type        = number
  default     = 30
}

variable "alb_health_check_matcher" {
  description = "ALB health check matcher"
  type        = string
  default     = "200"
}

variable "alb_stickiness_enabled" {
  description = "Enable stickiness for ALB target groups"
  type        = bool
  default     = true
}

variable "alb_stickiness_cookie_duration" {
  description = "ALB stickiness cookie duration"
  type        = number
  default     = 86400
}

variable "background_job_health_check_path" {
  description = "Background job health check path"
  type        = string
  default     = "/health"
}

variable "allowed_cidr_blocks" {
  description = "Allowed CIDR blocks"
  type        = list(string)
}

variable "enable_https" {
  description = "Enable HTTPS listener on ALB"
  type        = bool
  default     = false
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener"
  type        = string
  default     = ""
}

variable "custom_domain_name" {
  description = "Custom domain name for the ALB"
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Log retention days"
  type        = number
}

variable "s3_versioning_enabled" {
  description = "Enable versioning for S3 buckets"
  type        = bool
  default     = true
}

variable "s3_encryption_algorithm" {
  description = "S3 encryption algorithm"
  type        = string
  default     = "AES256"
}

variable "s3_block_public_access" {
  description = "Block public access for S3 buckets"
  type        = bool
  default     = true
}

variable "s3_records_export_lifecycle_days" {
  description = "Days before expiring records export files"
  type        = number
  default     = 30
}

variable "s3_records_export_noncurrent_version_days" {
  description = "Days before expiring noncurrent versions"
  type        = number
  default     = 7
}

variable "ecs_container_insights_enabled" {
  description = "Enable container insights for ECS clusters"
  type        = bool
  default     = true
}

variable "cloudwatch_alarm_opensearch_cpu_threshold" {
  description = "OpenSearch CPU alarm threshold"
  type        = number
  default     = 80
}

variable "cloudwatch_alarm_opensearch_cpu_evaluation_periods" {
  description = "OpenSearch CPU alarm evaluation periods"
  type        = number
  default     = 2
}

variable "cloudwatch_alarm_opensearch_cpu_period" {
  description = "OpenSearch CPU alarm period"
  type        = number
  default     = 300
}

variable "cloudwatch_alarm_kinesis_iterator_age_threshold" {
  description = "Kinesis iterator age alarm threshold (milliseconds)"
  type        = number
  default     = 60000
}

variable "cloudwatch_alarm_kinesis_iterator_age_period" {
  description = "Kinesis iterator age alarm period"
  type        = number
  default     = 300
}

variable "cloudwatch_alarm_search_api_cpu_threshold" {
  description = "Search API CPU alarm threshold"
  type        = number
  default     = 80
}

variable "cloudwatch_alarm_search_api_cpu_evaluation_periods" {
  description = "Search API CPU alarm evaluation periods"
  type        = number
  default     = 2
}

variable "cloudwatch_alarm_search_api_cpu_period" {
  description = "Search API CPU alarm period"
  type        = number
  default     = 300
}

variable "flink_config_bucket_name" {
  description = "Flink config bucket name"
  type        = string
}

variable "rds_script_bucket_name" {
  description = "RDS script bucket name"
  type        = string
}

variable "ecr_repository_names" {
  description = "ECR repository names"
  type        = list(string)
}

variable "rds_secret_name" {
  description = "RDS secret name"
  type        = string
}

variable "enable_vpc_endpoints" {
  description = "Enable VPC endpoints"
  type        = bool
}

variable "enable_ecr_scanning" {
  description = "Enable ECR scanning"
  type        = bool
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

variable "opensearch_secret_name" {
  description = "OpenSearch master credentials secret name"
  type        = string
}

variable "kinesis_stream_name" {
  description = "Kinesis stream name"
  type        = string
}

variable "dynamodb_table_name_full" {
  description = "Full DynamoDB table name"
  type        = string
}

variable "sqs_export_jobs_name" {
  description = "SQS export jobs queue name"
  type        = string
}

variable "sqs_export_jobs_dlq_name" {
  description = "SQS export jobs DLQ name"
  type        = string
}

variable "s3_flink_config_bucket_name" {
  description = "S3 bucket name for Flink config"
  type        = string
}

variable "s3_rds_scripts_bucket_name" {
  description = "S3 bucket name for RDS scripts"
  type        = string
}

variable "s3_records_export_bucket_name" {
  description = "S3 bucket name for records export"
  type        = string
}

variable "alb_name" {
  description = "ALB name"
  type        = string
}

variable "alb_target_group_search_api_name" {
  description = "ALB target group name for search API"
  type        = string
}

variable "alb_target_group_background_job_name" {
  description = "ALB target group name for background job"
  type        = string
}

variable "ecs_cluster_debezium_name" {
  description = "ECS cluster name for Debezium"
  type        = string
}

variable "ecs_cluster_search_api_name" {
  description = "ECS cluster name for search API"
  type        = string
}

variable "ecs_task_definition_debezium_name" {
  description = "ECS task definition name for Debezium"
  type        = string
}

variable "ecs_task_definition_search_api_name" {
  description = "ECS task definition name for search API"
  type        = string
}

variable "ecs_task_definition_background_job_name" {
  description = "ECS task definition name for background job"
  type        = string
}

variable "ecs_service_debezium_name" {
  description = "ECS service name for Debezium"
  type        = string
}

variable "ecs_service_search_api_name" {
  description = "ECS service name for search API"
  type        = string
}

variable "ecs_service_background_job_name" {
  description = "ECS service name for background job"
  type        = string
}

variable "cloudwatch_log_group_debezium_name" {
  description = "CloudWatch log group name for Debezium"
  type        = string
}

variable "cloudwatch_log_group_search_api_name" {
  description = "CloudWatch log group name for search API"
  type        = string
}

variable "cloudwatch_log_group_background_job_name" {
  description = "CloudWatch log group name for background job"
  type        = string
}

variable "cloudwatch_log_group_flink_name" {
  description = "CloudWatch log group name for Flink"
  type        = string
}

variable "cloudwatch_alarm_opensearch_cpu_name" {
  description = "CloudWatch alarm name for OpenSearch CPU"
  type        = string
}

variable "cloudwatch_alarm_kinesis_iterator_age_name" {
  description = "CloudWatch alarm name for Kinesis iterator age"
  type        = string
}

variable "cloudwatch_alarm_search_api_cpu_name" {
  description = "CloudWatch alarm name for search API CPU"
  type        = string
}

variable "security_group_opensearch_name" {
  description = "Security group name for OpenSearch"
  type        = string
}

variable "security_group_debezium_ecs_name" {
  description = "Security group name for Debezium ECS"
  type        = string
}

variable "security_group_search_api_ecs_name" {
  description = "Security group name for search API ECS"
  type        = string
}

variable "security_group_alb_internal_name" {
  description = "Security group name for internal ALB"
  type        = string
}

variable "security_group_flink_name" {
  description = "Security group name for Flink"
  type        = string
}

variable "subnet_private_name_prefix" {
  description = "Prefix for private subnet names"
  type        = string
}

variable "subnet_public_name_prefix" {
  description = "Prefix for public subnet names"
  type        = string
}

variable "route_table_private_name" {
  description = "Route table name for private subnets"
  type        = string
}

variable "ecr_repository_name_prefix" {
  description = "Prefix for ECR repository names"
  type        = string
}

variable "rds_secret_name_full" {
  description = "Full RDS credentials secret name"
  type        = string
}

variable "flink_application_name" {
  description = "Flink application name"
  type        = string
  default     = null
}

variable "vpc_endpoint_ecr_api_name" {
  description = "VPC endpoint name for ECR API"
  type        = string
}

variable "vpc_endpoint_ecr_dkr_name" {
  description = "VPC endpoint name for ECR DKR"
  type        = string
}

variable "vpc_endpoint_s3_name" {
  description = "VPC endpoint name for S3"
  type        = string
}

variable "vpc_endpoint_kinesis_name" {
  description = "VPC endpoint name for Kinesis"
  type        = string
}

variable "vpc_endpoint_secretsmanager_name" {
  description = "VPC endpoint name for Secrets Manager"
  type        = string
}

variable "vpc_endpoint_security_group_name" {
  description = "Security group name for VPC endpoints"
  type        = string
}

variable "flink_jar_filename" {
  description = "Flink application JAR filename in S3"
  type        = string
  default     = "operix-extraction-layer-1.0.0.jar"
}
