# Module Outputs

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
  value       = aws_kinesisanalyticsv2_application.flink.name
}

output "debezium_ecs_cluster_name" {
  description = "Debezium ECS cluster name"
  value       = aws_ecs_cluster.debezium.name
}

output "search_api_ecs_cluster_name" {
  description = "Search API ECS cluster name"
  value       = aws_ecs_cluster.search_api.name
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.main.dns_name
}

output "api_gateway_endpoint" {
  description = "API Gateway endpoint"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "vpc_link_id" {
  description = "VPC Link ID"
  value       = aws_api_gateway_vpc_link.main.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}
