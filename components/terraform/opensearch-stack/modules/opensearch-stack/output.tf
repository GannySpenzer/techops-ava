
output "opensearch_domain_endpoint" {
  description = "OpenSearch domain endpoint"
  value       = aws_opensearch_domain.main.endpoint
}

output "opensearch_domain_arn" {
  description = "OpenSearch domain ARN"
  value       = aws_opensearch_domain.main.arn
}

output "dynamodb_table_name" {
  description = "DynamoDB table name"
  value       = aws_dynamodb_table.staging.name
}

output "kinesis_stream_name" {
  description = "Kinesis stream name"
  value       = aws_kinesis_stream.main.name
}

output "flink_application_name" {
  description = "Flink application name"
  value       = var.enable_flink_application ? aws_kinesisanalyticsv2_application.flink[0].name : null
}

output "debezium_ecs_cluster_name" {
  description = "Debezium ECS cluster name"
  value       = aws_ecs_cluster.debezium.name
}

output "search_api_ecs_cluster_name" {
  description = "Search API ECS cluster name"
  value       = aws_ecs_cluster.search_api.name
}

output "internal_alb_dns_name" {
  description = "Internal ALB DNS name (for Middleware API to connect)"
  value       = aws_lb.internal.dns_name
}

output "internal_alb_arn" {
  description = "Internal ALB ARN"
  value       = aws_lb.internal.arn
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "sqs_export_queue_url" {
  description = "Export jobs queue URL"
  value       = aws_sqs_queue.export_jobs.url
}

output "sqs_export_queue_arn" {
  description = "Export jobs queue ARN"
  value       = aws_sqs_queue.export_jobs.arn
}

output "s3_exports_bucket_name" {
  description = "Records export bucket name"
  value       = aws_s3_bucket.records_export.id
}

output "s3_exports_bucket_arn" {
  description = "Records export bucket ARN"
  value       = aws_s3_bucket.records_export.arn
}
