locals {
  enabled                = coalesce(module.this.enabled, true)
  replication_group_name = coalesce(module.this.name, "elasticache-${random_string.elasticache_random_suffix[0].result}")
  sg_description         = coalesce(var.sg_description, "ElastiCache security group for component: ${local.replication_group_name}")

  multi_az  = var.automatic_failover_enabled ? true : var.multi_az_enabled
  num_nodes = var.automatic_failover_enabled || var.multi_az_enabled ? max(var.num_cache_clusters, 2) : var.num_cache_clusters
}

module "elasticache_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  name    = local.replication_group_name
  context = module.this.context
}

resource "random_string" "elasticache_random_suffix" {
  count   = local.enabled ? 1 : 0
  length  = 6
  special = false
  upper   = false
}

resource "aws_elasticache_replication_group" "this" {
  count = local.enabled ? 1 : 0

  replication_group_id = local.replication_group_name
  description          = coalesce(var.description, "ElastiCache replication group: ${local.replication_group_name}")

  engine             = var.engine
  engine_version     = var.engine_version
  node_type          = var.node_type
  port               = var.port
  num_cache_clusters = local.num_nodes

  automatic_failover_enabled = var.automatic_failover_enabled
  multi_az_enabled           = local.multi_az

  parameter_group_name = var.parameter_group_name
  subnet_group_name    = var.subnet_group_name
  security_group_ids   = var.security_group_ids

  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  kms_key_id                 = var.kms_key_id

  snapshot_retention_limit = var.snapshot_retention_limit
  snapshot_window          = var.snapshot_window
  maintenance_window       = var.maintenance_window

  notification_topic_arn     = var.notification_topic_arn
  auto_minor_version_upgrade = var.auto_minor_version_upgrade

  tags = merge(
    module.elasticache_label.tags,
    module.this.tags
  )

  dynamic "log_delivery_configuration" {
    for_each = var.log_delivery_configuration
    content {
      destination      = log_delivery_configuration.value.destination
      destination_type = log_delivery_configuration.value.destination_type
      log_format       = log_delivery_configuration.value.log_format
      log_type         = log_delivery_configuration.value.log_type
    }
  }
}

