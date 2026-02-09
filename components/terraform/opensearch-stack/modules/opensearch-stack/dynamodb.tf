resource "aws_dynamodb_table" "staging" {
  name         = var.dynamodb_table_name_full
  billing_mode = var.dynamodb_billing_mode
  hash_key     = "id"
  range_key    = "timestamp"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "N"
  }

  ttl {
    attribute_name = var.dynamodb_ttl_attribute
    enabled        = var.dynamodb_ttl_enabled
  }

  point_in_time_recovery {
    enabled = var.dynamodb_point_in_time_recovery
  }

  server_side_encryption {
    enabled = var.dynamodb_server_side_encryption
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-staging"
    }
  )
}
