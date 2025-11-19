output "replication_group_id" {
  description = "The ID of the ElastiCache Replication Group"
  value       = local.enabled ? aws_elasticache_replication_group.this[0].id : null
}

output "replication_group_arn" {
  description = "The ARN of the ElastiCache Replication Group"
  value       = local.enabled ? aws_elasticache_replication_group.this[0].arn : null
}

output "configuration_endpoint_address" {
  description = "The configuration endpoint address to allow host discovery"
  value       = local.enabled ? try(aws_elasticache_replication_group.this[0].configuration_endpoint_address, null) : null
}

output "primary_endpoint_address" {
  description = "The address of the endpoint for the primary node in the replication group"
  value       = local.enabled ? try(aws_elasticache_replication_group.this[0].primary_endpoint_address, null) : null
}

output "primary_endpoint_port" {
  description = "The port of the endpoint for the primary node in the replication group"
  value       = local.enabled ? var.port : null
}

output "reader_endpoint_address" {
  description = "The address of the endpoint for the reader node in the replication group"
  value       = local.enabled ? try(aws_elasticache_replication_group.this[0].reader_endpoint_address, null) : null
}

output "reader_endpoint_port" {
  description = "The port of the endpoint for the reader node in the replication group"
  value       = local.enabled ? var.port : null
}

