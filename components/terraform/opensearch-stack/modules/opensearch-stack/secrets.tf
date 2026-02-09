resource "aws_secretsmanager_secret" "rds_credentials" {
  name = var.rds_secret_name_full

  tags = merge(
    var.tags,
    {
      Name = var.rds_secret_name_full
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
