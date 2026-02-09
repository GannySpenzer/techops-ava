resource "aws_secretsmanager_secret" "rds_credentials" {
  name        = "opx-eus1-secret-rdscreds-dev"
  description = "RDS credentials for Debezium"

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-secret-rdscreds-dev"
    }
  )
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    username = "placeholder"
    password = "placeholder"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
