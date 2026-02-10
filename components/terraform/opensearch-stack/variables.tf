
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

variable "opensearch_ebs_volume_type" {
  type    = string
  default = "gp3"
}

variable "opensearch_ebs_iops" {
  type    = number
  default = 3000
}

variable "opensearch_ebs_throughput" {
  type    = number
  default = 125
}

variable "opensearch_encrypt_at_rest" {
  type    = bool
  default = true
}

variable "opensearch_node_to_node_encryption" {
  type    = bool
  default = true
}

variable "opensearch_enforce_https" {
  type    = bool
  default = true
}

variable "opensearch_tls_security_policy" {
  type    = string
  default = "Policy-Min-TLS-1-2-2019-07"
}

variable "opensearch_advanced_security_enabled" {
  type    = bool
  default = true
}

variable "opensearch_internal_user_database_enabled" {
  type    = bool
  default = true
}

variable "opensearch_master_user_name" {
  type    = string
  default = "admin"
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

variable "dynamodb_ttl_enabled" {
  type    = bool
  default = true
}

variable "dynamodb_ttl_attribute" {
  type    = string
  default = "ttl"
}

variable "dynamodb_point_in_time_recovery" {
  type    = bool
  default = true
}

variable "dynamodb_server_side_encryption" {
  type    = bool
  default = true
}

variable "kinesis_stream_mode" {
  type    = string
  default = "ON_DEMAND"
}

variable "kinesis_shard_count" {
  type    = number
  default = null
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

variable "alb_enable_http2" {
  type    = bool
  default = true
}

variable "alb_enable_deletion_protection" {
  type    = bool
  default = false
}

variable "alb_target_group_deregistration_delay" {
  type    = number
  default = 30
}

variable "alb_health_check_enabled" {
  type    = bool
  default = true
}

variable "alb_health_check_healthy_threshold" {
  type    = number
  default = 2
}

variable "alb_health_check_unhealthy_threshold" {
  type    = number
  default = 2
}

variable "alb_health_check_timeout" {
  type    = number
  default = 5
}

variable "alb_health_check_interval" {
  type    = number
  default = 30
}

variable "alb_health_check_matcher" {
  type    = string
  default = "200"
}

variable "alb_stickiness_enabled" {
  type    = bool
  default = true
}

variable "alb_stickiness_cookie_duration" {
  type    = number
  default = 86400
}

variable "background_job_health_check_path" {
  type    = string
  default = "/health"
}

variable "sqs_delay_seconds" {
  type    = number
  default = 0
}

variable "sqs_max_message_size" {
  type    = number
  default = 262144
}

variable "sqs_message_retention_seconds" {
  type    = number
  default = 1209600
}

variable "sqs_receive_wait_time_seconds" {
  type    = number
  default = 20
}

variable "sqs_visibility_timeout_seconds" {
  type    = number
  default = 300
}

variable "sqs_max_receive_count" {
  type    = number
  default = 3
}

variable "s3_versioning_enabled" {
  type    = bool
  default = true
}

variable "s3_encryption_algorithm" {
  type    = string
  default = "AES256"
}

variable "s3_block_public_access" {
  type    = bool
  default = true
}

variable "s3_records_export_lifecycle_days" {
  type    = number
  default = 30
}

variable "s3_records_export_noncurrent_version_days" {
  type    = number
  default = 7
}

variable "ecs_container_insights_enabled" {
  type    = bool
  default = true
}

variable "cloudwatch_alarm_opensearch_cpu_threshold" {
  type    = number
  default = 80
}

variable "cloudwatch_alarm_opensearch_cpu_evaluation_periods" {
  type    = number
  default = 2
}

variable "cloudwatch_alarm_opensearch_cpu_period" {
  type    = number
  default = 300
}

variable "cloudwatch_alarm_kinesis_iterator_age_threshold" {
  type    = number
  default = 60000
}

variable "cloudwatch_alarm_kinesis_iterator_age_period" {
  type    = number
  default = 300
}

variable "cloudwatch_alarm_search_api_cpu_threshold" {
  type    = number
  default = 80
}

variable "cloudwatch_alarm_search_api_cpu_evaluation_periods" {
  type    = number
  default = 2
}

variable "cloudwatch_alarm_search_api_cpu_period" {
  type    = number
  default = 300
}

variable "log_retention_days" {
  type    = number
  default = 7
}

variable "allowed_cidr_blocks" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "enable_https" {
  type    = bool
  default = false
}

variable "acm_certificate_arn" {
  type    = string
  default = ""
}

variable "custom_domain_name" {
  type    = string
  default = ""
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

variable "opensearch_domain_name" {
  type = string
}

variable "opensearch_secret_name" {
  type = string
}

variable "kinesis_stream_name" {
  type = string
}

variable "dynamodb_table_name_full" {
  type = string
}

variable "sqs_export_jobs_name" {
  type = string
}

variable "sqs_export_jobs_dlq_name" {
  type = string
}

variable "s3_flink_config_bucket_name" {
  type = string
}

variable "s3_rds_scripts_bucket_name" {
  type = string
}

variable "s3_records_export_bucket_name" {
  type = string
}

variable "alb_name" {
  type = string
}

variable "alb_target_group_search_api_name" {
  type = string
}

variable "alb_target_group_background_job_name" {
  type = string
}

variable "ecs_cluster_debezium_name" {
  type = string
}

variable "ecs_cluster_search_api_name" {
  type = string
}

variable "ecs_task_definition_debezium_name" {
  type = string
}

variable "ecs_task_definition_search_api_name" {
  type = string
}

variable "ecs_task_definition_background_job_name" {
  type = string
}

variable "ecs_service_debezium_name" {
  type = string
}

variable "ecs_service_search_api_name" {
  type = string
}

variable "ecs_service_background_job_name" {
  type = string
}

variable "cloudwatch_log_group_debezium_name" {
  type = string
}

variable "cloudwatch_log_group_search_api_name" {
  type = string
}

variable "cloudwatch_log_group_background_job_name" {
  type = string
}

variable "cloudwatch_log_group_flink_name" {
  type = string
}

variable "cloudwatch_alarm_opensearch_cpu_name" {
  type = string
}

variable "cloudwatch_alarm_kinesis_iterator_age_name" {
  type = string
}

variable "cloudwatch_alarm_search_api_cpu_name" {
  type = string
}

variable "security_group_opensearch_name" {
  type = string
}

variable "security_group_debezium_ecs_name" {
  type = string
}

variable "security_group_search_api_ecs_name" {
  type = string
}

variable "security_group_alb_internal_name" {
  type = string
}

variable "security_group_flink_name" {
  type = string
}

variable "subnet_private_name_prefix" {
  type = string
}

variable "subnet_public_name_prefix" {
  type = string
}

variable "route_table_private_name" {
  type = string
}

variable "ecr_repository_name_prefix" {
  type = string
}

variable "rds_secret_name_full" {
  type = string
}

variable "flink_application_name" {
  type    = string
  default = null
}

variable "vpc_endpoint_ecr_api_name" {
  type = string
}

variable "vpc_endpoint_ecr_dkr_name" {
  type = string
}

variable "vpc_endpoint_s3_name" {
  type = string
}

variable "vpc_endpoint_kinesis_name" {
  type = string
}

variable "vpc_endpoint_secretsmanager_name" {
  type = string
}

variable "vpc_endpoint_security_group_name" {
  type = string
}
