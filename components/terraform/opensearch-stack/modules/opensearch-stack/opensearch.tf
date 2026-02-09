resource "aws_opensearch_domain" "main" {
  domain_name    = "opx-${module.this.stage}-opensearch"
  engine_version = var.opensearch_version

  depends_on = [aws_iam_service_linked_role.opensearch]

  cluster_config {
    instance_type  = var.opensearch_instance_type
    instance_count = var.opensearch_instance_count

    dedicated_master_enabled = var.opensearch_dedicated_master_enabled
    dedicated_master_type    = var.opensearch_dedicated_master_type
    dedicated_master_count   = var.opensearch_dedicated_master_count

    zone_awareness_enabled = var.opensearch_zone_awareness_enabled
  }

  vpc_options {
    subnet_ids         = [aws_subnet.private[0].id]
    security_group_ids = [aws_security_group.opensearch.id]
  }

  ebs_options {
    ebs_enabled = true
    volume_size = var.opensearch_ebs_volume_size
    volume_type = "gp3"
    iops        = 3000
    throughput  = 125
  }

  encrypt_at_rest {
    enabled = true
  }

  node_to_node_encryption {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  advanced_security_options {
    enabled                        = true
    internal_user_database_enabled = true
    master_user_options {
      master_user_name     = "admin"
      master_user_password = random_password.opensearch_master.result
    }
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-domain"
    }
  )
}

resource "random_password" "opensearch_master" {
  length  = 16
  special = true
}

resource "aws_secretsmanager_secret" "opensearch_master" {
  name = "secret-${var.name}-opensearch-master-${module.this.stage}"
  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "opensearch_master" {
  secret_id = aws_secretsmanager_secret.opensearch_master.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.opensearch_master.result
  })
}
