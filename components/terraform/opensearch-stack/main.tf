module "opensearch_stack" {
  source = "./modules/opensearch-stack"

  count = module.this.enabled ? 1 : 0
  name  = module.this.name

  # VPC Configuration
  vpc_id                = var.vpc_id
  private_subnet_cidrs  = var.private_subnet_cidrs
  public_subnet_cidrs   = var.public_subnet_cidrs
  availability_zones    = var.availability_zones

  # OpenSearch Configuration
  opensearch_version    = var.opensearch_version
  opensearch_instance_type = var.opensearch_instance_type
  opensearch_instance_count = var.opensearch_instance_count
  opensearch_ebs_volume_size = var.opensearch_ebs_volume_size
  opensearch_dedicated_master_enabled = var.opensearch_dedicated_master_enabled
  opensearch_dedicated_master_type = var.opensearch_dedicated_master_type
  opensearch_dedicated_master_count = var.opensearch_dedicated_master_count
  opensearch_zone_awareness_enabled = var.opensearch_zone_awareness_enabled

  # DynamoDB Configuration
  dynamodb_table_name   = var.dynamodb_table_name
  dynamodb_billing_mode = var.dynamodb_billing_mode
  dynamodb_read_capacity = var.dynamodb_read_capacity
  dynamodb_write_capacity = var.dynamodb_write_capacity

  # Kinesis Configuration
  kinesis_shard_count   = var.kinesis_shard_count
  kinesis_retention_period = var.kinesis_retention_period

  # Flink Configuration
  flink_runtime_environment = var.flink_runtime_environment
  flink_parallelism     = var.flink_parallelism
  flink_parallelism_per_kpu = var.flink_parallelism_per_kpu

  # ECS Debezium Configuration
  debezium_image        = var.debezium_image
  debezium_cpu          = var.debezium_cpu
  debezium_memory       = var.debezium_memory
  debezium_desired_count = var.debezium_desired_count

  # ECS Search API Configuration
  search_api_image      = var.search_api_image
  search_api_cpu        = var.search_api_cpu
  search_api_memory     = var.search_api_memory
  search_api_desired_count = var.search_api_desired_count

  # RDS Configuration (Existing)
  rds_endpoint          = var.rds_endpoint
  rds_security_group_id = var.rds_security_group_id
  rds_database_name     = var.rds_database_name

  # ALB Configuration
  alb_internal          = var.alb_internal
  alb_health_check_path = var.alb_health_check_path

  # API Gateway Configuration
  api_gateway_name      = var.api_gateway_name
  api_gateway_stage_name = var.api_gateway_stage_name

  # CloudWatch Configuration
  log_retention_days    = var.log_retention_days

  # S3 Configuration
  flink_config_bucket_name = var.flink_config_bucket_name
  rds_script_bucket_name = var.rds_script_bucket_name

  # ECR Configuration
  ecr_repository_names  = var.ecr_repository_names

  # Secrets Manager
  rds_secret_name       = var.rds_secret_name

  # VPC Endpoints
  enable_vpc_endpoints  = var.enable_vpc_endpoints

  # Inspector
  enable_ecr_scanning   = var.enable_ecr_scanning

  tags    = module.this.tags
  context = module.this.context
}
