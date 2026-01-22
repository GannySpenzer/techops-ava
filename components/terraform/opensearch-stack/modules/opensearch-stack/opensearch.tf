# OpenSearch Domain
resource "aws_opensearch_domain" "main" {
  domain_name    = "os-${var.name}-domain-${module.this.stage}"
  engine_version = var.opensearch_version

  cluster_config {
    # Data nodes
    instance_type  = var.opensearch_instance_type
    instance_count = var.opensearch_instance_count
    
    # Dedicated master nodes
    dedicated_master_enabled = var.opensearch_dedicated_master_enabled
    dedicated_master_type    = var.opensearch_dedicated_master_type
    dedicated_master_count   = var.opensearch_dedicated_master_count
    
    # Zone awareness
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

# Random password for OpenSearch master user
resource "random_password" "opensearch_master" {
  length  = 16
  special = true
}

# Store OpenSearch master password in Secrets Manager
resource "aws_secretsmanager_secret" "opensearch_master" {
  name = "secret-${var.name}-opensearch-master-${module.this.stage}"
  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "opensearch_master" {
  secret_id     = aws_secretsmanager_secret.opensearch_master.id
  secret_string = jsonencode({
    username = "admin"
    password = random_password.opensearch_master.result
  })
}

# OpenSearch Domain Policy
resource "aws_opensearch_domain_policy" "main" {
  domain_name = aws_opensearch_domain.main.domain_name

  access_policies = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "*"
        }
        Action   = "es:*"
        Resource = "${aws_opensearch_domain.main.arn}/*"
        Condition = {
          IpAddress = {
            "aws:SourceIp" = [data.aws_vpc.main.cidr_block]
          }
        }
      }
    ]
  })
}
