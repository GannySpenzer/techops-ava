locals {
  enabled = coalesce(var.enabled, module.this.enabled, true)
  efs_name    = coalesce(var.name, module.this.name, "efs-${random_string.efs_random_suffix[0].result}")
  sg_description = coalesce(var.sg_description, "EFS security group for component: ${local.efs_name}") 
  performance_mode = var.performance_mode == "provisioned" ? var.provisioned_throughput_in_mibps : null
} 

module "efs_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  name    = local.efs_name
  context = module.this.context
}

resource "random_string" "efs_random_suffix" {
  count = local.enabled ? 1 : 0
  length  = 6
  special = false
  upper   = false
}

resource "aws_security_group" "efs_sg" {
  count = local.enabled ? 1 : 0
  name        = "${module.efs_label.name}-sg"
  description = local.sg_description
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${module.efs_label.name}-sg"
  }
}

resource "aws_efs_file_system" "efs" {
  count = local.enabled ? 1 : 0
  creation_token = module.efs_label.name
  encrypted      = var.encrypted
  performance_mode = var.performance_mode
  throughput_mode = var.throughput_mode
  provisioned_throughput_in_mibps = local.performance_mode

  tags = {
    Name = module.efs_label.name
  }

  dynamic "lifecycle_policy" {
    for_each = var.lifecycle_policy
    content {
      transition_to_ia                    = lookup(lifecycle_policy.value, "transition_to_ia", null)
      transition_to_primary_storage_class = lookup(lifecycle_policy.value, "transition_to_primary_storage_class", null)
    }
  }
}

resource "aws_efs_mount_target" "efs_mt" {
  count = local.enabled ? length(var.vpc_subnet_ids) : 0
  file_system_id  = aws_efs_file_system.efs[0].id
  subnet_id       = element(var.vpc_subnet_ids, count.index)
  security_groups = [aws_security_group.efs_sg[0].id]
}
