output "replication_group_id" {
  description = "The ID of the ElastiCache Replication Group"
  value       = var.enabled ? module.elasticache[0].replication_group_id : null
}

output "replication_group_arn" {
  description = "The ARN of the ElastiCache Replication Group"
  value       = module.this.enabled ? module.elasticache[0].replication_group_arn : null
}

output "configuration_endpoint_address" {
  description = "The configuration endpoint address to allow host discovery"
  value       = module.this.enabled ? module.elasticache[0].configuration_endpoint_address : null
}

output "primary_endpoint_address" {
  description = "The address of the endpoint for the primary node in the replication group"
  value       = module.this.enabled ? module.elasticache[0].primary_endpoint_address : null
}

output "primary_endpoint_port" {
  description = "The port of the endpoint for the primary node in the replication group"
  value       = module.this.enabled ? module.elasticache[0].primary_endpoint_port : null
}

output "reader_endpoint_address" {
  description = "The address of the endpoint for the reader node in the replication group"
  value       = module.this.enabled ? module.elasticache[0].reader_endpoint_address : null
}

output "reader_endpoint_port" {
  description = "The port of the endpoint for the reader node in the replication group"
  value       = module.this.enabled ? module.elasticache[0].reader_endpoint_port : null
}

