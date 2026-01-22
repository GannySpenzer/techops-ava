output "opensearch_domain_endpoint" {
  description = "OpenSearch domain endpoint"
  value       = try(module.opensearch_stack[0].opensearch_domain_endpoint, null)
}

output "opensearch_domain_arn" {
  description = "OpenSearch domain ARN"
  value       = try(module.opensearch_stack[0].opensearch_domain_arn, null)
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = try(module.opensearch_stack[0].dynamodb_table_name, null)
}

output "kinesis_stream_name" {
  description = "Kinesis stream name"
  value       = try(module.opensearch_stack[0].kinesis_stream_name, null)
}

output "flink_application_name" {
  description = "Flink application name"
  value       = try(module.opensearch_stack[0].flink_application_name, null)
}

output "debezium_ecs_cluster_name" {
  description = "Debezium ECS cluster name"
  value       = try(module.opensearch_stack[0].debezium_ecs_cluster_name, null)
}

output "search_api_ecs_cluster_name" {
  description = "Search API ECS cluster name"
  value       = try(module.opensearch_stack[0].search_api_ecs_cluster_name, null)
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = try(module.opensearch_stack[0].alb_dns_name, null)
}

output "api_gateway_endpoint" {
  description = "API Gateway endpoint"
  value       = try(module.opensearch_stack[0].api_gateway_endpoint, null)
}

output "vpc_link_id" {
  description = "VPC Link ID"
  value       = try(module.opensearch_stack[0].vpc_link_id, null)
}

# Outputs for Application Repo CI/CD Integration

output "ecs_service_names" {
  description = "ECS service names for application deployments"
  value = {
    debezium   = try(module.opensearch_stack[0].debezium_ecs_service_name, null)
    search_api = try(module.opensearch_stack[0].search_api_ecs_service_name, null)
  }
}

output "ecr_repository_urls" {
  description = "ECR repository URLs for Docker image pushes"
  value = {
    debezium   = try(module.opensearch_stack[0].ecr_repository_debezium_url, null)
    search_api = try(module.opensearch_stack[0].ecr_repository_search_api_url, null)
  }
}

output "s3_bucket_names" {
  description = "S3 bucket names for configuration storage"
  value = {
    flink_config   = try(module.opensearch_stack[0].s3_flink_config_bucket, null)
    rds_scripts    = try(module.opensearch_stack[0].s3_rds_scripts_bucket, null)
    records_export = try(module.opensearch_stack[0].s3_records_export_bucket, null)
  }
}

output "iam_role_arns" {
  description = "IAM role ARNs for ECS tasks"
  value = {
    ecs_execution_role   = try(module.opensearch_stack[0].iam_ecs_execution_role_arn, null)
    debezium_task_role   = try(module.opensearch_stack[0].iam_debezium_task_role_arn, null)
    search_api_task_role = try(module.opensearch_stack[0].iam_search_api_task_role_arn, null)
  }
}

output "secrets_manager_arns" {
  description = "Secrets Manager ARNs for application access"
  value = {
    rds_credentials   = try(module.opensearch_stack[0].secret_rds_credentials_arn, null)
    opensearch_master = try(module.opensearch_stack[0].secret_opensearch_master_arn, null)
  }
}

output "cloudwatch_log_groups" {
  description = "CloudWatch log group names for application logging"
  value = {
    debezium   = try(module.opensearch_stack[0].cloudwatch_log_group_debezium, null)
    search_api = try(module.opensearch_stack[0].cloudwatch_log_group_search_api, null)
  }
}

output "networking" {
  description = "Networking configuration for ECS tasks"
  value = {
    vpc_id             = var.vpc_id
    private_subnet_ids = try(module.opensearch_stack[0].private_subnet_ids, null)
    security_group_ids = {
      debezium   = try(module.opensearch_stack[0].security_group_debezium_id, null)
      search_api = try(module.opensearch_stack[0].security_group_search_api_id, null)
    }
  }
}

output "infrastructure_config" {
  description = "Complete infrastructure configuration for application repo"
  value = {
    region              = var.region
    environment         = var.environment
    stage               = var.stage
    opensearch_endpoint = try(module.opensearch_stack[0].opensearch_domain_endpoint, null)
    kinesis_stream_name = try(module.opensearch_stack[0].kinesis_stream_name, null)
    dynamodb_table_name = try(module.opensearch_stack[0].dynamodb_table_name, null)
    rds_endpoint        = var.rds_endpoint
    rds_database_name   = var.rds_database_name
  }
}
