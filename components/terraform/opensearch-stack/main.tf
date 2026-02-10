module "opensearch_stack" {
  source = "./modules/opensearch-stack"

  count = module.this.enabled ? 1 : 0
  name  = module.this.name

  vpc_id               = var.vpc_id
  nat_gateway_id       = var.nat_gateway_id
  private_subnet_cidrs = var.private_subnet_cidrs
  public_subnet_cidrs  = var.public_subnet_cidrs
  availability_zones   = var.availability_zones

  opensearch_version                  = var.opensearch_version
  opensearch_instance_type            = var.opensearch_instance_type
  opensearch_instance_count           = var.opensearch_instance_count
  opensearch_ebs_volume_size          = var.opensearch_ebs_volume_size
  opensearch_ebs_volume_type          = var.opensearch_ebs_volume_type
  opensearch_ebs_iops                 = var.opensearch_ebs_iops
  opensearch_ebs_throughput           = var.opensearch_ebs_throughput
  opensearch_encrypt_at_rest          = var.opensearch_encrypt_at_rest
  opensearch_node_to_node_encryption  = var.opensearch_node_to_node_encryption
  opensearch_enforce_https            = var.opensearch_enforce_https
  opensearch_tls_security_policy      = var.opensearch_tls_security_policy
  opensearch_advanced_security_enabled = var.opensearch_advanced_security_enabled
  opensearch_internal_user_database_enabled = var.opensearch_internal_user_database_enabled
  opensearch_master_user_name         = var.opensearch_master_user_name
  opensearch_dedicated_master_enabled = var.opensearch_dedicated_master_enabled
  opensearch_dedicated_master_type    = var.opensearch_dedicated_master_type
  opensearch_dedicated_master_count   = var.opensearch_dedicated_master_count
  opensearch_zone_awareness_enabled   = var.opensearch_zone_awareness_enabled

  dynamodb_table_name                = var.dynamodb_table_name
  dynamodb_billing_mode              = var.dynamodb_billing_mode
  dynamodb_read_capacity             = var.dynamodb_read_capacity
  dynamodb_write_capacity            = var.dynamodb_write_capacity
  dynamodb_ttl_enabled               = var.dynamodb_ttl_enabled
  dynamodb_ttl_attribute             = var.dynamodb_ttl_attribute
  dynamodb_point_in_time_recovery    = var.dynamodb_point_in_time_recovery
  dynamodb_server_side_encryption    = var.dynamodb_server_side_encryption

  kinesis_stream_mode      = var.kinesis_stream_mode
  kinesis_shard_count      = var.kinesis_shard_count
  kinesis_retention_period = var.kinesis_retention_period

  flink_runtime_environment = var.flink_runtime_environment
  flink_parallelism         = var.flink_parallelism
  flink_parallelism_per_kpu = var.flink_parallelism_per_kpu
  enable_flink_application  = var.enable_flink_application

  debezium_image         = var.debezium_image
  debezium_cpu           = var.debezium_cpu
  debezium_memory        = var.debezium_memory
  debezium_desired_count = var.debezium_desired_count

  search_api_image         = var.search_api_image
  search_api_cpu           = var.search_api_cpu
  search_api_memory        = var.search_api_memory
  search_api_desired_count = var.search_api_desired_count

  background_job_image         = var.background_job_image
  background_job_cpu           = var.background_job_cpu
  background_job_memory        = var.background_job_memory
  background_job_desired_count = var.background_job_desired_count

  rds_endpoint          = var.rds_endpoint
  rds_security_group_id = var.rds_security_group_id
  rds_database_name     = var.rds_database_name

  alb_health_check_path                      = var.alb_health_check_path
  alb_enable_http2                           = var.alb_enable_http2
  alb_enable_deletion_protection             = var.alb_enable_deletion_protection
  alb_target_group_deregistration_delay      = var.alb_target_group_deregistration_delay
  alb_health_check_enabled                   = var.alb_health_check_enabled
  alb_health_check_healthy_threshold         = var.alb_health_check_healthy_threshold
  alb_health_check_unhealthy_threshold       = var.alb_health_check_unhealthy_threshold
  alb_health_check_timeout                   = var.alb_health_check_timeout
  alb_health_check_interval                  = var.alb_health_check_interval
  alb_health_check_matcher                   = var.alb_health_check_matcher
  alb_stickiness_enabled                     = var.alb_stickiness_enabled
  alb_stickiness_cookie_duration             = var.alb_stickiness_cookie_duration
  background_job_health_check_path           = var.background_job_health_check_path

  sqs_delay_seconds              = var.sqs_delay_seconds
  sqs_max_message_size           = var.sqs_max_message_size
  sqs_message_retention_seconds  = var.sqs_message_retention_seconds
  sqs_receive_wait_time_seconds  = var.sqs_receive_wait_time_seconds
  sqs_visibility_timeout_seconds = var.sqs_visibility_timeout_seconds
  sqs_max_receive_count          = var.sqs_max_receive_count

  s3_versioning_enabled                       = var.s3_versioning_enabled
  s3_encryption_algorithm                     = var.s3_encryption_algorithm
  s3_block_public_access                      = var.s3_block_public_access
  s3_records_export_lifecycle_days            = var.s3_records_export_lifecycle_days
  s3_records_export_noncurrent_version_days   = var.s3_records_export_noncurrent_version_days

  ecs_container_insights_enabled = var.ecs_container_insights_enabled

  cloudwatch_alarm_opensearch_cpu_threshold           = var.cloudwatch_alarm_opensearch_cpu_threshold
  cloudwatch_alarm_opensearch_cpu_evaluation_periods  = var.cloudwatch_alarm_opensearch_cpu_evaluation_periods
  cloudwatch_alarm_opensearch_cpu_period              = var.cloudwatch_alarm_opensearch_cpu_period
  cloudwatch_alarm_kinesis_iterator_age_threshold     = var.cloudwatch_alarm_kinesis_iterator_age_threshold
  cloudwatch_alarm_kinesis_iterator_age_period        = var.cloudwatch_alarm_kinesis_iterator_age_period
  cloudwatch_alarm_search_api_cpu_threshold           = var.cloudwatch_alarm_search_api_cpu_threshold
  cloudwatch_alarm_search_api_cpu_evaluation_periods  = var.cloudwatch_alarm_search_api_cpu_evaluation_periods
  cloudwatch_alarm_search_api_cpu_period              = var.cloudwatch_alarm_search_api_cpu_period

  log_retention_days = var.log_retention_days

  allowed_cidr_blocks    = var.allowed_cidr_blocks
  enable_https           = var.enable_https
  acm_certificate_arn    = var.acm_certificate_arn
  custom_domain_name     = var.custom_domain_name

  flink_config_bucket_name = var.flink_config_bucket_name
  rds_script_bucket_name   = var.rds_script_bucket_name

  ecr_repository_names = var.ecr_repository_names

  rds_secret_name = var.rds_secret_name

  enable_vpc_endpoints = var.enable_vpc_endpoints

  enable_ecr_scanning = var.enable_ecr_scanning

  iam_roles = var.iam_roles

  opensearch_domain_name                      = var.opensearch_domain_name
  opensearch_secret_name                      = var.opensearch_secret_name
  kinesis_stream_name                         = var.kinesis_stream_name
  dynamodb_table_name_full                    = var.dynamodb_table_name_full
  sqs_export_jobs_name                        = var.sqs_export_jobs_name
  sqs_export_jobs_dlq_name                    = var.sqs_export_jobs_dlq_name
  s3_flink_config_bucket_name                 = var.s3_flink_config_bucket_name
  s3_rds_scripts_bucket_name                  = var.s3_rds_scripts_bucket_name
  s3_records_export_bucket_name               = var.s3_records_export_bucket_name
  alb_name                                    = var.alb_name
  alb_target_group_search_api_name            = var.alb_target_group_search_api_name
  alb_target_group_background_job_name        = var.alb_target_group_background_job_name
  ecs_cluster_debezium_name                   = var.ecs_cluster_debezium_name
  ecs_cluster_search_api_name                 = var.ecs_cluster_search_api_name
  ecs_task_definition_debezium_name           = var.ecs_task_definition_debezium_name
  ecs_task_definition_search_api_name         = var.ecs_task_definition_search_api_name
  ecs_task_definition_background_job_name     = var.ecs_task_definition_background_job_name
  ecs_service_debezium_name                   = var.ecs_service_debezium_name
  ecs_service_search_api_name                 = var.ecs_service_search_api_name
  ecs_service_background_job_name             = var.ecs_service_background_job_name
  cloudwatch_log_group_debezium_name          = var.cloudwatch_log_group_debezium_name
  cloudwatch_log_group_search_api_name        = var.cloudwatch_log_group_search_api_name
  cloudwatch_log_group_background_job_name    = var.cloudwatch_log_group_background_job_name
  cloudwatch_log_group_flink_name             = var.cloudwatch_log_group_flink_name
  cloudwatch_alarm_opensearch_cpu_name        = var.cloudwatch_alarm_opensearch_cpu_name
  cloudwatch_alarm_kinesis_iterator_age_name  = var.cloudwatch_alarm_kinesis_iterator_age_name
  cloudwatch_alarm_search_api_cpu_name        = var.cloudwatch_alarm_search_api_cpu_name
  security_group_opensearch_name              = var.security_group_opensearch_name
  security_group_debezium_ecs_name            = var.security_group_debezium_ecs_name
  security_group_search_api_ecs_name          = var.security_group_search_api_ecs_name
  security_group_alb_internal_name            = var.security_group_alb_internal_name
  security_group_flink_name                   = var.security_group_flink_name
  subnet_private_name_prefix                  = var.subnet_private_name_prefix
  subnet_public_name_prefix                   = var.subnet_public_name_prefix
  route_table_private_name                    = var.route_table_private_name
  ecr_repository_name_prefix                  = var.ecr_repository_name_prefix
  rds_secret_name_full                        = var.rds_secret_name_full
  flink_application_name                      = var.flink_application_name

  vpc_endpoint_ecr_api_name           = var.vpc_endpoint_ecr_api_name
  vpc_endpoint_ecr_dkr_name           = var.vpc_endpoint_ecr_dkr_name
  vpc_endpoint_s3_name                = var.vpc_endpoint_s3_name
  vpc_endpoint_kinesis_name           = var.vpc_endpoint_kinesis_name
  vpc_endpoint_secretsmanager_name    = var.vpc_endpoint_secretsmanager_name
  vpc_endpoint_security_group_name    = var.vpc_endpoint_security_group_name

  tags    = module.this.tags
  context = module.this.context
}
