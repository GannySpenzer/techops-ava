resource "aws_opensearch_domain" "main" {
  domain_name    = var.opensearch_domain_name
  engine_version = var.opensearch_version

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
    volume_type = var.opensearch_ebs_volume_type
    iops        = var.opensearch_ebs_iops
    throughput  = var.opensearch_ebs_throughput
  }

  encrypt_at_rest {
    enabled = var.opensearch_encrypt_at_rest
  }

  node_to_node_encryption {
    enabled = var.opensearch_node_to_node_encryption
  }

  domain_endpoint_options {
    enforce_https       = var.opensearch_enforce_https
    tls_security_policy = var.opensearch_tls_security_policy
  }

  advanced_security_options {
    enabled                        = var.opensearch_advanced_security_enabled
    internal_user_database_enabled = var.opensearch_internal_user_database_enabled
    master_user_options {
      master_user_name     = var.opensearch_master_user_name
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
  name = var.opensearch_secret_name
  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "opensearch_master" {
  secret_id = aws_secretsmanager_secret.opensearch_master.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.opensearch_master.result
  })
}
